namespace Irshad_Telecom.DTO.BrandDto
{
    public class BrandReturnDto
    {
        public int Id { get; set; }
        public string Name { get; set; }    
        public string ImageUrl { get; set; }
        public DateTime CreatedAt { get; set; }
        public bool isDeleted { get; set; }
        public int? ProductCount { get; set; }
        public DateTime? DeletedTime { get; set; }
        public DateTime? UpdatedAt { get; set; }
    }
}
