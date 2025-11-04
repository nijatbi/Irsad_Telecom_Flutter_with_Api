namespace Irshad_Telecom.DTO.AnswerDtos
{
    public class ReturnAnswerDto
    {
        public string Title { get; set; }
        public int Id { get; set; }
        public string HeaderName { get; set; }
        public bool isDeleted { get; set; }
        public DateTime CreatedTime { get; set; }
        public string Description { get; set; }
    }
}
