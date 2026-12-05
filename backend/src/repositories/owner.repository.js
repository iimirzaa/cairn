
const mongoose = require('mongoose');
const Owner = require('../models/Owner');
const OwnerRepositoryInterface = require('./interfaces/owner.repository.interface');

class OwnerRepository extends OwnerRepositoryInterface {

  async findByEmail(email) {
    return Owner.findOne({ email })
      .select(
        '+passwordHash +otpPurpose +otpHash +otpExpiresAt ' +
        '+otpAttempts +otpLastSentAt +otpLockedUntil ' +
        '+refreshTokenHash +refreshTokenExpiresAt'
      )
      .exec();
  }

  async findByCompanyName(normalizedName) {
    return Owner.findOne({
      companyNameNormalized: normalizedName
    })
      .select('_id emailVerified')
      .lean()
      .exec();
  }

  async create(data) {
    return Owner.create(data);
  }

  async updateUnverified(ownerId, data) {
    return Owner.findOneAndUpdate(
      { _id: ownerId, emailVerified: false },
      {
        $set: {
          ...data,
          otpPurpose: null,
          otpHash: null,
          otpExpiresAt: null,
          otpAttempts: 0,
          otpLockedUntil: null
        }
      },
      {
        returnDocument: 'after',
        runValidators: true
      }
    )
      .select('+otpLastSentAt')
      .exec();
  }

  async saveOtp(ownerId, challenge, resendBefore) {
    const filter = { _id: ownerId };

    if (resendBefore) {
      filter.$or = [
        { otpLastSentAt: null },
        { otpLastSentAt: mongoose.trusted({ $exists: false }) },
        { otpLastSentAt: mongoose.trusted({ $lte: resendBefore }) }
      ];
    }

    return Owner.findOneAndUpdate(
      filter,
      { $set: challenge },
      { returnDocument: 'after', runValidators: true }
    ).exec();
  }

  async clearOtp(ownerId) {
    return Owner.findByIdAndUpdate(ownerId, {
      $set: {
        otpPurpose: null,
        otpHash: null,
        otpExpiresAt: null,
        otpAttempts: 0,
        otpLockedUntil: null
      }
    }).exec();
  }

  async consumeOtp(ownerId, purpose, expectedHash, now, maxAttempts) {
    return Owner.findOneAndUpdate(
      {
        _id: ownerId,
        otpPurpose: purpose,
        otpHash: expectedHash,
        otpExpiresAt: mongoose.trusted({ $gt: now }),
        otpAttempts: mongoose.trusted({ $lt: maxAttempts }),
        $or: [
          { otpLockedUntil: null },
          { otpLockedUntil: mongoose.trusted({ $lte: now }) }
        ]
      },
      {
        $set: {
          otpPurpose: null,
          otpHash: null,
          otpExpiresAt: null,
          otpAttempts: 0,
          otpLastSentAt: null,
          otpLockedUntil: null
        }
      },
      { returnDocument: 'after' }
    ).exec();
  }

  
async incrementOtpAttempts(
  ownerId,
  purpose,
  expectedHash,
  maxAttempts,
  lockUntil
) {
  return Owner.updateOne(
    {
      _id: ownerId,
      otpPurpose: purpose,
      otpHash: expectedHash
    },
    [
      {
        $set: {
          otpAttempts: {
            $add: [
              { $ifNull: ['$otpAttempts', 0] },
              1
            ]
          }
        }
      },
      {
        $set: {
          otpLockedUntil: {
            $cond: [
              { $gte: ['$otpAttempts', maxAttempts] },
              lockUntil,
              '$otpLockedUntil'
            ]
          }
        }
      }
    ],
    {
      updatePipeline: true
    }
  ).exec();
}


  async findById(ownerId) {
    return Owner.findById(ownerId)
      .select(
        '+refreshTokenHash +refreshTokenExpiresAt tokenVersion emailVerified'
      )
      .exec();
  }

  async updatePasswordAndRevoke(ownerId, expectedVersion, passwordHash) {
    const versionFilter = expectedVersion === 0
      ? mongoose.trusted({ $in: [0, null] })
      : expectedVersion;

    return Owner.findOneAndUpdate(
      {
        _id: ownerId,
        tokenVersion: versionFilter
      },
      {
        $set: {
          passwordHash,
          refreshTokenHash: null,
          refreshTokenExpiresAt: null,
          otpPurpose: null,
          otpHash: null,
          otpExpiresAt: null,
          otpAttempts: 0,
          otpLastSentAt: null,
          otpLockedUntil: null
        },
        $inc: { tokenVersion: 1 }
      },
      { returnDocument: 'after' }
    ).exec();
  }

  async activateVerifiedAccount(ownerId) {
    return Owner.findOneAndUpdate(
      { _id: ownerId, emailVerified: false },
      {
        $set: {
          emailVerified: true,
          emailVerifiedAt: new Date(),
          otpPurpose: null,
          otpHash: null,
          otpExpiresAt: null,
          otpAttempts: 0,
          otpLastSentAt: null,
          otpLockedUntil: null
        }
      },
      { returnDocument: 'after' }
    ).exec();
  }

  async incrementTokenVersion(ownerId) {
    return Owner.findOneAndUpdate(
      { _id: ownerId, emailVerified: true },
      { $inc: { tokenVersion: 1 } },
      { returnDocument: 'after' }
    ).exec();
  }

  async setInitialRefreshToken(ownerId, version, hash, expiresAt) {
    return Owner.findOneAndUpdate(
      {
        _id: ownerId,
        tokenVersion: version,
        emailVerified: true
      },
      {
        $set: {
          refreshTokenHash: hash,
          refreshTokenExpiresAt: expiresAt
        }
      },
      { returnDocument: 'after' }
    ).exec();
  }

  async rotateRefreshToken(ownerId, oldVersion, oldHash, newHash, expiresAt) {
    return Owner.findOneAndUpdate(
      {
        _id: ownerId,
        tokenVersion: oldVersion,
        refreshTokenHash: oldHash,
        refreshTokenExpiresAt: mongoose.trusted({ $gt: new Date() }),
        emailVerified: true
      },
      {
        $set: {
          refreshTokenHash: newHash,
          refreshTokenExpiresAt: expiresAt
        },
        $inc: { tokenVersion: 1 }
      },
      { returnDocument: 'after' }
    ).exec();
  }

  async revokeRefreshToken(ownerId, version, hash) {
    return Owner.findOneAndUpdate(
      {
        _id: ownerId,
        tokenVersion: version,
        refreshTokenHash: hash
      },
      {
        $set: {
          refreshTokenHash: null,
          refreshTokenExpiresAt: null
        },
        $inc: { tokenVersion: 1 }
      },
      { returnDocument: 'after' }
    ).exec();
  }

  async getCompanyProfile(ownerId) {
    return Owner.findOne({ _id: ownerId, emailVerified: true })
      .select('companyName companyProfile')
      .lean()
      .exec();
  }

  async saveCompanyProfile(ownerId, profile) {
    return Owner.findOneAndUpdate(
      { _id: ownerId, emailVerified: true },
      { $set: {
        'companyProfile.legalName': profile.legalName,
        'companyProfile.addressLine1': profile.addressLine1,
        'companyProfile.addressLine2': profile.addressLine2 || '',
        'companyProfile.city': profile.city,
        'companyProfile.state': profile.state || '',
        'companyProfile.postalCode': profile.postalCode || '',
        'companyProfile.country': profile.country,
        'companyProfile.businessType': profile.businessType,
        'companyProfile.fleetSize': profile.fleetSize,
        'companyProfile.registrationNumber': profile.registrationNumber || '',
        'companyProfile.completedAt': new Date()
      } },
      { returnDocument: 'after', runValidators: true }
    ).select('companyName companyProfile').lean().exec();
  }

  async findPublicById(ownerId) {
    return Owner.findById(ownerId)
      .select(
        'fullName companyName email phone role emailVerified tokenVersion createdAt updatedAt'
      )
      .lean()
      .exec();
  }
}

module.exports = OwnerRepository;
