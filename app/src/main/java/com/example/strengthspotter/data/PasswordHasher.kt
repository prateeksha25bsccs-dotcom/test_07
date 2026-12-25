package com.example.strengthspotter.data

import java.security.MessageDigest
import java.security.SecureRandom
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec
import kotlin.io.encoding.Base64
import kotlin.io.encoding.ExperimentalEncodingApi

/**
 * Secure local password hashing.
 * - PBKDF2WithHmacSHA256 with a per-account random salt
 * - 120,000 iterations (mobile-friendly, far stronger than plain text/MD5/SHA1)
 * - Constant-time comparison to avoid timing leaks
 * Passwords are NEVER stored or logged.
 */
@OptIn(ExperimentalEncodingApi::class)
object PasswordHasher {
    const val ITERATIONS = 120_000
    private const val KEY_LENGTH_BITS = 256
    private const val SALT_BYTES = 16

    fun hash(password: String, salt: ByteArray = randomSalt(), iterations: Int = ITERATIONS): String {
        val spec = PBEKeySpec(password.toCharArray(), salt, iterations, KEY_LENGTH_BITS)
        val factory = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256")
        val bytes = factory.generateSecret(spec).encoded
        spec.clearPassword()
        return Base64.Default.encode(bytes)
    }

    fun hashRecovery(email: String, username: String, salt: ByteArray = randomSalt()): Pair<String, String> {
        val normalized = "${email.trim().lowercase()}|${username.trim().lowercase()}"
        return encodeSalt(salt) to hash(normalized, salt)
    }

    fun verifyRecovery(email: String, username: String, account: AccountEntity): Boolean {
        if (account.recoverySalt.isBlank() || account.recoveryHash.isBlank()) return false
        val (_, hashValue) = hashRecovery(email, username, decodeSalt(account.recoverySalt))
        return constantTimeEquals(hashValue, account.recoveryHash)
    }

    fun verify(password: String, account: AccountEntity): Boolean {
        val candidate = hash(password, decodeSalt(account.salt), account.iterations)
        return constantTimeEquals(candidate, account.passwordHash)
    }

    fun randomSalt(): ByteArray = ByteArray(SALT_BYTES).also { SecureRandom().nextBytes(it) }
    fun encodeSalt(bytes: ByteArray): String = Base64.Default.encode(bytes)
    fun decodeSalt(value: String): ByteArray = Base64.Default.decode(value)

    private fun constantTimeEquals(a: String, b: String): Boolean =
        MessageDigest.isEqual(a.toByteArray(Charsets.UTF_8), b.toByteArray(Charsets.UTF_8))
}
