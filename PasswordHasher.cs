using System;
using System.Security.Cryptography;

namespace POSInventorySystem
{
    internal static class PasswordHasher
    {
        private const int Iterations = 210000;
        private const int SaltSize = 16;
        private const int HashSize = 32;
        private const string FormatPrefix = "PBKDF2-SHA256";

        // Stored hashes include the algorithm, work factor, random salt, and derived hash for verification.
        internal static string HashPassword(string password)
        {
            byte[] salt = new byte[SaltSize];
            using (var random = RandomNumberGenerator.Create())
            {
                random.GetBytes(salt);
            }

            byte[] hash = DeriveHash(password, salt, Iterations);
            return string.Join("$", FormatPrefix, Iterations.ToString(),
                Convert.ToBase64String(salt), Convert.ToBase64String(hash));
        }

        internal static bool VerifyPassword(string password, string storedHash)
        {
            if (string.IsNullOrEmpty(password) || password.Length > 128 || string.IsNullOrEmpty(storedHash))
            {
                return false;
            }

            string[] parts = storedHash.Split('$');
            int iterations;
            if (parts.Length != 4 || parts[0] != FormatPrefix ||
                !int.TryParse(parts[1], out iterations) || iterations < 100000 || iterations > 1000000)
            {
                return false;
            }

            byte[] salt;
            byte[] expectedHash;
            try
            {
                salt = Convert.FromBase64String(parts[2]);
                expectedHash = Convert.FromBase64String(parts[3]);
            }
            catch (FormatException)
            {
                return false;
            }

            if (salt.Length != SaltSize || expectedHash.Length != HashSize)
            {
                return false;
            }

            byte[] actualHash = DeriveHash(password, salt, iterations);
            // Compare every byte so a mismatch does not reveal the first differing position.
            int difference = 0;
            for (int i = 0; i < expectedHash.Length; i++)
            {
                difference |= expectedHash[i] ^ actualHash[i];
            }

            return difference == 0;
        }

        private static byte[] DeriveHash(string password, byte[] salt, int iterations)
        {
            using (var pbkdf2 = new Rfc2898DeriveBytes(password, salt, iterations, HashAlgorithmName.SHA256))
            {
                return pbkdf2.GetBytes(HashSize);
            }
        }
    }
}
