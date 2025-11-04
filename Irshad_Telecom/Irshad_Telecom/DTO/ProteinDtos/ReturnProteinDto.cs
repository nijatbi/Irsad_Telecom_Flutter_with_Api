namespace Irshad_Telecom.DTO.ProteinDtos
{
    public class ReturnProteinDto
    {
        public int Id { get; set; }
        public string Name { get; set; }
        public string ImageUrl { get; set; }
        public int Count { get; set; }  
        public bool IsDeleted { get; set; }
        public string CreatedTime { get; set; }
    }
}
