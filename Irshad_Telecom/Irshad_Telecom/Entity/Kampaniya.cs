namespace Irshad_Telecom.Entity
{
    public class Kampaniya:BaseEntity
    {
        public string ImageUrl { get; set; }
        public DateTime StartTime { get; set; }
        public DateTime EndTime { get; set; }
        public string Title { get; set; }
        public string Description { get; set; }
        public List<Product>? Products { get; set; }
        public Kampaniya()
        {
            Products = new List<Product>();
        }
    }
}
