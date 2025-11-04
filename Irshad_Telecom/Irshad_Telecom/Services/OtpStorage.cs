using System.Collections.Concurrent;

namespace Irshad_Telecom.Services
{
    public static class OtpStorage
    {
        private static ConcurrentDictionary<string, string> otpDictionary = new();

        public static void Store(string phoneNumber, string otp)
        {
            otpDictionary[phoneNumber] = otp;
        }

        public static bool Validate(string phoneNumber, string otp)
        {
            if (otpDictionary.TryGetValue(phoneNumber, out var correctOtp))
            {
                if (correctOtp == otp)
                {
                    otpDictionary.TryRemove(phoneNumber, out _); // Birdəfəlik istifadə
                    return true;
                }
            }
            return false;
        }
    }
}
