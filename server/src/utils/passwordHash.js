/**
 * Password Hashing Utility
 * Uses Node.js built-in crypto.scryptSync with per-password random 16-byte salt.
 * Stored format: scrypt$<saltHex>$<derivedKeyHex>
 */

const crypto = require('crypto');

const KEY_LENGTH = 64;

function hashPassword(plainPassword) {
  if (!plainPassword || typeof plainPassword !== 'string') {
    throw new Error('Password must be a non-empty string.');
  }
  const salt = crypto.randomBytes(16).toString('hex');
  const derivedKey = crypto.scryptSync(plainPassword, salt, KEY_LENGTH).toString('hex');
  return `scrypt$${salt}$${derivedKey}`;
}

function verifyPassword(plainPassword, storedHash) {
  if (!plainPassword || !storedHash || typeof storedHash !== 'string') {
    return false;
  }
  const parts = storedHash.split('$');
  if (parts.length !== 3 || parts[0] !== 'scrypt') {
    return false;
  }
  const [, salt, originalHex] = parts;
  const derivedBuffer = crypto.scryptSync(plainPassword, salt, KEY_LENGTH);
  const originalBuffer = Buffer.from(originalHex, 'hex');
  if (derivedBuffer.length !== originalBuffer.length) {
    return false;
  }
  return crypto.timingSafeEqual(derivedBuffer, originalBuffer);
}

function isHashedPassword(value) {
  return typeof value === 'string' && value.startsWith('scrypt$') && value.split('$').length === 3;
}

function sanitizeProfile(profile) {
  if (!profile || typeof profile !== 'object') return profile;
  const { password, ...safeProfile } = profile;
  return safeProfile;
}

module.exports = {
  hashPassword,
  verifyPassword,
  isHashedPassword,
  sanitizeProfile,
};
