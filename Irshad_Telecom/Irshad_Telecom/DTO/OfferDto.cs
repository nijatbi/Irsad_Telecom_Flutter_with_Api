using FluentValidation;

namespace Irshad_Telecom.DTO
{
    public class OfferDto
    {
        public string NameAndSurname { get; set; }
        public string Phone { get; set; }
        public string Message{ get; set;}
    }
    public class OfferDtoValidator:AbstractValidator<OfferDto> {
        public OfferDtoValidator()
        {
            RuleFor(x => x.Message).MaximumLength(2000).WithMessage("Text is bigger 2000 simvol");
            RuleFor(x => x.NameAndSurname).MaximumLength(100).WithMessage("Name and Surname is bigger 100 simvol");
        }

    }
}
