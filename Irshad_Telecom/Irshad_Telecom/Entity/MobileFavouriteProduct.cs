namespace Irshad_Telecom.Entity
{
    public class MobileFavouriteProduct
    {
        public int Id { get; set; }
        public int ProductId { get; set; }
        public Product Product { get; set; }
        public int MobileFavouriteId { get; set; }
        public int Count { get; set; }
        public bool isFavorite { get; set; }
        public MobileFavourite MobileFavourite { get; set; }
    }
}
    