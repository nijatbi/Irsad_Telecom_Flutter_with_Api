namespace Irshad_Telecom.Entity
{
    public class MobileBasketProduct
    {
        public int Id { get; set; }
        public int ProductId { get; set; }
        public Product Product { get; set; }
        public int MobileBasketId { get; set; }
        public MobileBasket MobileBasket { get; set; }
        public int Count { get; set; }
        public bool isBasket { get; set; }
    }
}
