namespace Irshad_Telecom.Entity
{
    public class ProductNotificiation
    {
        public int Id { get; set; } 
        public string NameandSurname { get; set; }    
        public string Email { get; set; }
        public int ProductId { get; set; }
        public Product Product { get; set; }
    }
}
