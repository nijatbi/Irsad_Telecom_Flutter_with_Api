using Irshad_Telecom.Entity;

namespace Irshad_Telecom.DTO.ProductDtos
{
    public class ReturnProductDto
    {
        public string Name { get; set; }
        public string? Description { get; set; }
        public double Price { get; set; }
        public double? PricePercent { get; set; }
        public bool GoldZemanet { get; set; }
        public List<ReturnProductImageDto> ImageUrl { get; set; }
        public int Id { get; set; }
        public string CreatedTime { get; set; }
        public bool isDeleted { get; set; }
        public string ZemanetDate { get; set; }
        public float ProductCode { get; set; }
          public string BrandName { get; set; }
        public string CategoryName { get; set; }
        public int? GoldPrice { get; set; }
        public Kampaniya Kampaniya { get; set; }
        public int Count { get; set; }
        public int? ClickNumber { get; set; }

        public int? commentCount;

        public List<ReturnProductCommentDto>? Comments { get; set; }
        public List<ReturnProductFeatureDto> Features { get; set; }
        public ReturnProductDto()
        {
            ImageUrl = new List<ReturnProductImageDto>();
            Comments = new List<ReturnProductCommentDto>();
            Features = new List<ReturnProductFeatureDto>();
        }
    }
}
