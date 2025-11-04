namespace Irshad_Telecom.Entity
{
    public class MobileFavourite
    {
        public int Id { get; set; }
        public string? IpAddress { get; set; }
        public string? EmailAddres { get; set; }
        public DateTime CreatedTime { get; set; } = DateTime.UtcNow;
        public List<MobileFavouriteProduct> Products { get; set; }
        public MobileFavourite()
        {
            Products = new List<MobileFavouriteProduct>();
        }

    }
}
