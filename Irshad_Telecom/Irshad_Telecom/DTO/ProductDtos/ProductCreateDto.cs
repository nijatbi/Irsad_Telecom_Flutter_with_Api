namespace Irshad_Telecom.DTO.ProductDtos
{
    public class ProductCreateDto
    {
        public string Name { get; set; }
        public string? Description { get; set; }
        public double Price { get; set; }
        public double? PricePercent { get; set; }
        public bool GoldZemanet { get; set; }
        public int? KampaniyaId { get; set; }
        public int BrandId { get; set; }
        public int CategoryId { get; set; }
        public string ZemanetDate { get; set; }
        public int? GoldPrice { get; set; }
        public int Count { get; set; }
        public bool isOnline { get; set; }
        public List<IFormFile> Files { get; set; }
        public ProductCreateDto()
        {
            Files = new List<IFormFile>();
        }


    }
}
