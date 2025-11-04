namespace Irshad_Telecom.DTO.MobileBasket
{
    public class ReturnBasketProduct
    {
        public int Id { get; set; } 
        public string Name { get; set; }
        public string? Description { get; set; }
        public string CategoryName { get; set; }
        public double Price { get; set; }
        public double? PricePercent { get; set; }
        public string ImageUrl { get; set; }
        public int Count { get; set; }
    }
}
