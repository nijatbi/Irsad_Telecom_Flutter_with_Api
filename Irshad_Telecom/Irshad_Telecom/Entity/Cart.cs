namespace Irshad_Telecom.Entity
{
    public class Cart
    {
        public int Id { get; set; }
        public string IpAddress { get; set; }   
        public DateTime LastTime { get; set; }= DateTime.UtcNow;
        public List<BasketProduct>? Products { get; set; }
        public Cart()
        {
            Products = new List<BasketProduct>();
        }

    }
}
