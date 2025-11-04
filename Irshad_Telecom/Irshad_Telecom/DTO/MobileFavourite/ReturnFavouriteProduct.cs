using Irshad_Telecom.DTO.ProductDtos;
using Microsoft.AspNetCore.Routing.Constraints;

namespace Irshad_Telecom.DTO.MobileFavourite
{
    public class ReturnFavouriteProduct
    {
        public string İmage{ get; set; }
        public string Name { get; set; }
        public int id { get; set; }
        public double Price { get; set; }
        public double? PricePercent { get; set; }
        public string CategoryName { get; set; }
        public int Count { get; set; }

    }
}
