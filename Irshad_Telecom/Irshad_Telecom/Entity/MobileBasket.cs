namespace Irshad_Telecom.Entity
{
    public class MobileBasket
    {
        public int Id { get; set; }
        public string? IpAdres { get; set; }
        public string? Email { get; set; }
        public DateTime CreatedTime { get; set; } = DateTime.UtcNow;

        public List<MobileBasketProduct> Products { get; set; }
        public MobileBasket()
        {
            Products = new List<MobileBasketProduct>();
        }
    }
}
