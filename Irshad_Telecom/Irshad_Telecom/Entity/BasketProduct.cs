namespace Irshad_Telecom.Entity
{
    public class BasketProduct
    {
        public int Id { get; set; } 
        public int ProductId { get; set; }
        public string Name { get; set; }    
        public double Price { get; set; }   
        public double? PricePercent { get; set; }
        public int Count { get; set; }
        public int CartId { get; set; }
        public Cart Cart { get; set; }  
        public string ImageUrl { get; set; }
        public string CategoryName { get; set; }

    }
}
