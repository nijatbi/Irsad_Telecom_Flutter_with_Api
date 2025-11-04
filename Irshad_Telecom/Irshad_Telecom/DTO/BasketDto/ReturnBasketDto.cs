namespace Irshad_Telecom.DTO.BasketDto
{
    public class ReturnBasketDto
    {
        public int Id { get; set; } 
        public string IpAddress { get; set; }   
        public DateTime LastTime { get; set; }
        public List<ReturnBasketProductDto> Products { get; set; }
        public ReturnBasketDto()
        {
            Products = new List<ReturnBasketProductDto>();
        }
    }
}
