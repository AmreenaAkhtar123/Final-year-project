
import mongoose from 'mongoose';

const facialEmotionHistorySchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },

    emotion: {
      type: String,
      required: true,
      enum: ['Angry', 'Happy', 'Sad', 'Neutral'],
    },

    confidence: {
      type: Number,
      required: true,
      min: 0,
      max: 1,
    },

    model: {
      type: String,
      default: 'ViT',
      trim: true,
    },
  },
  {
    timestamps: true,
  },
);

const FacialEmotionHistory = mongoose.model(
  'FacialEmotionHistory',
  facialEmotionHistorySchema,
);

export default FacialEmotionHistory;
