using Irshad_Telecom.Entity;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Irshad_Telecom.DAL.Configuration
{
    public class OfferConfiguration : IEntityTypeConfiguration<Offer>
    {
        void IEntityTypeConfiguration<Offer>.Configure(EntityTypeBuilder<Offer> builder)
        {
            builder.Property(x => x.Message).HasMaxLength(2000);
            builder.Property(x => x.NameAndSurname).HasMaxLength(100);
            
        }
    }
}
