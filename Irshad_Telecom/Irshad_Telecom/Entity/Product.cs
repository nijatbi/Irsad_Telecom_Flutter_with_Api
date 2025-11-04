namespace Irshad_Telecom.Entity
{
    public class Product:BaseEntity
    {
        public string Name { get; set; }
        public double Price { get; set; }
        public double? PricePercent { get; set; }
        public string? Description { get; set; }
        public float ProductCode { get; set; }
        public bool GoldZemanet { get; set; }
        public int? GoldPrice { get; set; }
        public int? KampaniyaId { get; set; }
        public Kampaniya? Kampaniya { get; set; }
        public Brand Brand { get; set; }
        public int BrandId { get; set; }
        public Category Category { get; set; }
        public int CategoryId { get; set; } 
        public string ZemanetDate { get; set; }
        public int Count { get; set; }
        public bool isOnline { get; set; }
        public List<ProductComment> ? Comments { get; set; }
        public List<ProductImage> Images { get; set; }  
        public List<ProductFeature>? Features { get; set; }
        public List<ProductNotificiation>? ProductNotificiations { get; set; }
        public int? ClickNumber { get; set; }
        public Product()
        {
            Comments = new List<ProductComment>();
            Features= new List<ProductFeature>();
            Images = new List<ProductImage>();
            ProductNotificiations = new List<ProductNotificiation>();
        }
    }
}
