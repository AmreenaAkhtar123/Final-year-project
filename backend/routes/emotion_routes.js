
import express from 'express';
import multer from 'multer';

import FacialEmotionHistory from '../models/FacialEmotionHistory.js';
import authMiddleware from '../middleware/auth_middleware.js';

const router = express.Router();

const mlServiceUrl = (
  process.env.ML_SERVICE_URL || 'http://127.0.0.1:8000'
).replace(/\/+$/, '');

const MAX_AUDIO_SIZE = 25 * 1024 * 1024; // 25 MB
const MAX_IMAGE_SIZE = 10 * 1024 * 1024; // 10 MB

// Separate upload limits for audio and images.
const voiceUpload = multer({
  storage: multer.memoryStorage(),
  limits: {
    fileSize: MAX_AUDIO_SIZE,
    files: 1,
  },
});

const facialUpload = multer({
  storage: multer.memoryStorage(),
  limits: {
    fileSize: MAX_IMAGE_SIZE,
    files: 1,
  },
});

const ALLOWED_IMAGE_TYPES = [
  'image/jpeg',
  'image/png',
  'image/webp',
];

// --------------------------------------------------
// TEXT EMOTION — EXISTING ROUTE PRESERVED
// POST /api/emotion/text
// --------------------------------------------------

router.post('/api/emotion/text', async (req, res) => {
  const { text, language = 'english' } = req.body ?? {};

  if (typeof text !== 'string' || !text.trim()) {
    return res.status(400).json({
      success: false,
      message: 'Please enter some text to analyze.',
    });
  }

  if (text.length > 10000) {
    return res.status(400).json({
      success: false,
      message: 'Text must not exceed 10000 characters.',
    });
  }

  if (
    typeof language !== 'string' ||
    language.toLowerCase() !== 'english'
  ) {
    return res.status(400).json({
      success: false,
      message: 'The text emotion model currently supports English only.',
    });
  }

  try {
    const response = await fetch(
      `${mlServiceUrl}/predict/text-emotion`,
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Accept: 'application/json',
        },
        body: JSON.stringify({
          text: text.trim(),
        }),
        signal: AbortSignal.timeout(60000),
      },
    );

    const result = await response.json().catch(() => ({}));

    if (!response.ok) {
      console.error('Text ML service error:', response.status, result);

      return res.status(response.status === 503 ? 503 : 502).json({
        success: false,
        message:
          'The emotion analysis service could not process your text.',
      });
    }

    if (
      typeof result.emotion !== 'string' ||
      typeof result.confidence !== 'number' ||
      !Number.isFinite(result.confidence) ||
      result.confidence < 0 ||
      result.confidence > 1 ||
      !result.scores
    ) {
      console.error('Invalid text ML response:', result);

      return res.status(502).json({
        success: false,
        message:
          'The emotion analysis service returned an invalid result.',
      });
    }

    return res.json({
      success: true,
      predicted_emotion: result.emotion,
      emotion: result.emotion,
      confidence: result.confidence,
      scores: result.scores,
    });
  } catch (error) {
    console.error('Text emotion request failed:', error.message);

    const timedOut = error.name === 'TimeoutError';

    return res.status(timedOut ? 504 : 503).json({
      success: false,
      message: timedOut
        ? 'Emotion analysis timed out. Please try again.'
        : 'The emotion analysis service is unavailable. Please try again.',
    });
  }
});

// --------------------------------------------------
// VOICE EMOTION — ENGLISH AND URDU
// POST /api/emotion/voice
// --------------------------------------------------

router.post(
  '/api/emotion/voice',
  voiceUpload.single('file'),
  async (req, res) => {
    const language = (
      typeof req.body?.language === 'string'
        ? req.body.language
        : 'english'
    ).trim().toLowerCase();

    if (!['english', 'urdu'].includes(language)) {
      return res.status(400).json({
        success: false,
        message: "Language must be 'english' or 'urdu'.",
      });
    }

    if (!req.file || !req.file.buffer?.length) {
      return res.status(400).json({
        success: false,
        message: 'Please upload an audio recording.',
      });
    }

    try {
      const formData = new FormData();

      formData.append('language', language);

      formData.append(
        'file',
        new Blob([req.file.buffer], {
          type: req.file.mimetype || 'application/octet-stream',
        }),
        req.file.originalname || 'recording.wav',
      );

      const response = await fetch(
        `${mlServiceUrl}/predict/voice-emotion`,
        {
          method: 'POST',
          headers: {
            Accept: 'application/json',
          },
          body: formData,
          signal: AbortSignal.timeout(120000),
        },
      );

      const result = await response.json().catch(() => ({}));

      if (!response.ok) {
        console.error(
          'Voice ML service error:',
          response.status,
          result,
        );

        return res.status(
          response.status === 503 ? 503 : 502,
        ).json({
          success: false,
          message:
            result.detail ||
            'The voice emotion service could not process your audio.',
        });
      }

      if (
        typeof result.emotion !== 'string' ||
        typeof result.confidence !== 'number'
      ) {
        console.error('Invalid voice ML response:', result);

        return res.status(502).json({
          success: false,
          message:
            'The voice emotion service returned an invalid result.',
        });
      }

      return res.json({
        success: true,
        model: result.model,
        language: result.language || language,
        predicted_emotion: result.emotion,
        emotion: result.emotion,
        confidence: result.confidence,
        scores: result.scores,
      });
    } catch (error) {
      console.error(
        'Voice emotion request failed:',
        error.message,
      );

      const timedOut = error.name === 'TimeoutError';

      return res.status(timedOut ? 504 : 503).json({
        success: false,
        message: timedOut
          ? 'Voice emotion analysis timed out. Please try again.'
          : 'The voice emotion service is unavailable. Please try again.',
      });
    }
  },
);



/* --------------------------------------------------
   FACIAL EMOTION — NEW ViT 4-CLASS MODEL
   POST /api/emotion/facial-vit
   Multipart field: file
-------------------------------------------------- */
router.post(
  '/api/emotion/facial-vit',
  authMiddleware,
  facialUpload.single('file'),
  async (req, res) => {
    if (!req.file || !req.file.buffer?.length) {
      return res.status(400).json({
        success: false,
        message: 'Please upload a facial image.',
      });
    }

    const imageType = (req.file.mimetype || '').toLowerCase();

    if (!ALLOWED_IMAGE_TYPES.includes(imageType)) {
      return res.status(400).json({
        success: false,
        message: 'Upload a JPEG, PNG, or WebP image.',
      });
    }

    try {
      const formData = new FormData();

      formData.append(
        'file',
        new Blob([req.file.buffer], {
          type: imageType,
        }),
        req.file.originalname || 'facial_image.jpg',
      );

      const response = await fetch(
        `${mlServiceUrl}/predict/facial-emotion-vit`,
        {
          method: 'POST',
          headers: {
            Accept: 'application/json',
          },
          body: formData,
          signal: AbortSignal.timeout(120000),
        },
      );

      const result = await response.json().catch(() => ({}));

      if (!response.ok) {
        console.error(
          'ViT facial ML service error:',
          response.status,
          result,
        );

        const statusCode =
          response.status === 503
            ? 503
            : response.status === 413
              ? 413
              : response.status === 400
                ? 400
                : 502;

        return res.status(statusCode).json({
          success: false,
          message:
            result.detail ||
            'The ViT facial emotion service could not process your image.',
        });
      }

      if (
        typeof result.emotion !== 'string' ||
        typeof result.confidence !== 'number' ||
        !result.scores
      ) {
        console.error('Invalid ViT facial ML response:', result);

        return res.status(502).json({
          success: false,
          message:
            'The ViT facial emotion service returned an invalid result.',
        });
      }

      const allowedEmotions = ['Angry', 'Happy', 'Sad', 'Neutral'];

      const normalizedEmotion =
        result.emotion.charAt(0).toUpperCase() +
        result.emotion.slice(1).toLowerCase();

      if (!allowedEmotions.includes(normalizedEmotion)) {
        return res.status(502).json({
          success: false,
          message: 'The facial emotion service returned an unsupported emotion.',
        });
      }

      const historyRecord = await FacialEmotionHistory.create({
        userId: req.user.userId,
        emotion: normalizedEmotion,
        confidence: result.confidence,
        model: result.model || 'ViT',
      });

      return res.json({
        success: true,
        model: result.model || 'ViT',
        predicted_emotion: normalizedEmotion,
        emotion: normalizedEmotion,
        confidence: result.confidence,
        scores: result.scores,
        historyId: historyRecord._id,
      });
    } catch (error) {
      console.error(
        'ViT facial emotion request failed:',
        error.message,
      );

      const timedOut = error.name === 'TimeoutError';

      return res.status(timedOut ? 504 : 503).json({
        success: false,
        message: timedOut
          ? 'ViT facial emotion analysis timed out. Please try again.'
          : 'The ViT facial emotion service is unavailable. Please try again.',
      });
    }
  },
);

// --------------------------------------------------
// FACIAL EMOTION HISTORY
// --------------------------------------------------

// GET /api/emotion/facial-history
router.get(
  '/api/emotion/facial-history',
  authMiddleware,
  async (req, res) => {
    try {
      const history = await FacialEmotionHistory.find({
        userId: req.user.userId,
      }).sort({ createdAt: -1 });

      return res.json({
        success: true,
        history,
      });
    } catch (error) {
      console.error('Failed to fetch facial emotion history:', error);

      return res.status(500).json({
        success: false,
        message: 'Unable to retrieve facial emotion history.',
      });
    }
  },
);

// DELETE /api/emotion/facial-history/:id
router.delete(
  '/api/emotion/facial-history/:id',
  authMiddleware,
  async (req, res) => {
    try {
      const deletedRecord = await FacialEmotionHistory.findOneAndDelete({
        _id: req.params.id,
        userId: req.user.userId,
      });

      if (!deletedRecord) {
        return res.status(404).json({
          success: false,
          message: 'History record not found.',
        });
      }

      return res.json({
        success: true,
        message: 'History record deleted successfully.',
      });
    } catch (error) {
      console.error('Failed to delete facial emotion record:', error);

      return res.status(500).json({
        success: false,
        message: 'Unable to delete history record.',
      });
    }
  },
);

// DELETE /api/emotion/facial-history
router.delete(
  '/api/emotion/facial-history',
  authMiddleware,
  async (req, res) => {
    try {
      await FacialEmotionHistory.deleteMany({
        userId: req.user.userId,
      });

      return res.json({
        success: true,
        message: 'Facial emotion history cleared successfully.',
      });
    } catch (error) {
      console.error('Failed to clear facial emotion history:', error);

      return res.status(500).json({
        success: false,
        message: 'Unable to clear facial emotion history.',
      });
    }
  },
);

// --------------------------------------------------
// EXPORT ROUTER
// --------------------------------------------------

export default function createEmotionRouter() {
  return router;
}
