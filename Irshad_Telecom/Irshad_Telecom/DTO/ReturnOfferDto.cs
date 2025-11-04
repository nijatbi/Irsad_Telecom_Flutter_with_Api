namespace Irshad_Telecom.DTO
{
    public class ReturnOfferDto
    {
        public string NameAndSurname { get; set; }
        public string Phone { get; set; }
        public string Message { get; set; }
        public int Id { get; set; }
        public bool? isDeleted { get; set; }
        public DateTime? SendTime { get; set; }

    }
}
