namespace Irshad_Telecom.Entity
{
    public class City:BaseEntity
    {
        public string Name { get; set; }
        public List<Tienda>? Tiendas { get; set; }
        public City()
        {
            Tiendas = new List<Tienda>();
        }
    }
}
