namespace Irshad_Telecom.DTO.MobileBasket
{
    public class ReturnMobileBasket
    {
        public string? Ip { get; set; }
        public string ? Email { get; set; }
        public List<ReturnBasketProduct>? Products { get; set; }
        public ReturnMobileBasket()
        {
            Products = new List<ReturnBasketProduct>();
        }
    }
}
