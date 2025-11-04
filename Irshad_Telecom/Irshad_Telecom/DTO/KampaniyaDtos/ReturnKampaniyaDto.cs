using Irshad_Telecom.DTO.ProductDtos;

namespace Irshad_Telecom.DTO.KampaniyaDtos
{
    public class ReturnKampaniyaDto
    {
        public int Id { get; set; }
        public string Title { get; set; }
        public string Description { get; set; }
        public DateTime EndTime { get; set; }
        public bool isDeleted { get; set; }
        public DateTime StartTime { get; set; }
        public DateTime? DeletedTime {  get; set; } 
        public string ImageUrl { get; set; }
        public List<ReturnProductDto> Products { get; set; }
        public ReturnKampaniyaDto()
        {
            Products = new List<ReturnProductDto>();
        }
    }
}
