namespace Irshad_Telecom.Entity
{
    public class Brand:BaseEntity
    {
        public string Name { get; set; }
        public string ImageUrl { get; set; }    
        public List<Product> ? Products { get; set; }
        public Brand()
        {
            Products = new List<Product>();
        }
    }
}
