namespace Irshad_Telecom.DTO
{
    public class OtpVerifyRequest
    {
        public string PhoneNumber { get; set; } = string.Empty;
        public string Otp { get; set; } = string.Empty;
    }
}
