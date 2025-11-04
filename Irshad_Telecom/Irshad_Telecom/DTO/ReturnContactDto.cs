namespace Irshad_Telecom.DTO
{
    public class ReturnContactDto
    {
        public string Name { get; set; }
        public string Email { get; set; }
        public int Id { get; set; }
        public string Phone { get; set; }
        public string Company { get; set; }
        public bool isDeleted { get; set; }
        public string? DeletedTime { get; set; }
        public string Datetime { get; set; }
        public string Message { get; set; }
    }
}
