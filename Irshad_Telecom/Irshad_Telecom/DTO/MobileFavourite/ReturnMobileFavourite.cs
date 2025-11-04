namespace Irshad_Telecom.DTO.MobileFavourite
{
    public class ReturnMobileFavourite
    {
        public List<ReturnFavouriteProduct> Products { get; set; }
        public string? IpAdres { get; set; }
        public string? Email { get; set; }
        public ReturnMobileFavourite()
        {
            Products = new List<ReturnFavouriteProduct>();
        }
    }
}
