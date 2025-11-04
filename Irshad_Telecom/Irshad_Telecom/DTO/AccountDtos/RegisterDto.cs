using FluentValidation;
using System.Text.RegularExpressions;

namespace Irshad_Telecom.DTO.AccountDtos
{
    public class RegisterDto
    {
        public string FullName { get; set; }
        public string FINCode { get; set; }
        public string Email { get; set; }
        public string Phone { get; set; }
        public string CustomerCode { get; set; }
        public string Password { get; set; }
        public string RepeatPass { get; set; }
    }
    public class RegisterDtoValidator : AbstractValidator<RegisterDto>
    {
        public RegisterDtoValidator()
        {
            RuleFor(x => x.Email).EmailAddress().WithMessage("Please correct email adress");
            RuleFor(x => x.FINCode).Length(8).WithMessage("Fin code sehv daxil edilib");
            RuleFor(r => r.Password).MinimumLength(8).WithMessage("8 Simvoldan yuxari olmalidir");
            RuleFor(r => r.RepeatPass).MinimumLength(8).WithMessage("8 Simvoldan yuxari olmalidir");
            RuleFor(transaction => transaction.Phone)
            .Matches(@"^\+994(?:\s*\d){9}$").WithMessage("Nomreni duzgun daxil edin");
            RuleFor(r => r).Custom((r, context) =>
            {
                if (r.Password != r.RepeatPass)
                {
                    context.AddFailure("RepeatPassword", "Eyni parol daxil edin");
                }
            });
        }
    }
}
