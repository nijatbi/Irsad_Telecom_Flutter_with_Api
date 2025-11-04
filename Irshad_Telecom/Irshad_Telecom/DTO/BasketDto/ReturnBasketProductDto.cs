namespace Irshad_Telecom.DTO.BasketDto
{
    public class ReturnBasketProductDto
    {
        public double Price { get; set; }
        public int Id { get; set; }
        public int Productİd { get; set; }
        public string ImageUrl { get; set; }
        public double? PricePercent { get; set; }
        public string Name { get; set; }
        public int Count { get; set; }  
        public string CategoryName { get; set; }

    }
}
