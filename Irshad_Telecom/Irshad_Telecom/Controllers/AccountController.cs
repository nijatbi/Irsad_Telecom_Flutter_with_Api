using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO;
using Irshad_Telecom.DTO.AccountDtos;
using Irshad_Telecom.DTO.BasketDto;
using Irshad_Telecom.Entity;
using Irshad_Telecom.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.VisualBasic;
using System.IdentityModel.Tokens.Jwt;
using System.Net;
using System.Net.Mail;
using System.Security.Claims;
using System.Text;
using System.Web;

namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class AccountController : ControllerBase
    {
        private readonly AppDBContext _context;
        private readonly UserManager<AppUser> _userManager;
        private readonly RoleManager<IdentityRole> _roleManager;
        private readonly SignInManager<AppUser> _signInManager;
        private readonly IConfiguration _config;
        public AccountController(AppDBContext context, UserManager<AppUser> userManager, RoleManager<IdentityRole> roleManager, SignInManager<AppUser> signInManager, IConfiguration config)
        {
            _context = context;
            _userManager = userManager;
            _roleManager = roleManager;
            _signInManager = signInManager;
            _config = config;
        }


        [HttpPost("registerWithNumber")]
        public async Task<IActionResult> RegisterWithNumber(string? number)
        {
            //if (number == null) return BadRequest("Nomre nuldur");
            //var existUser = _userManager.Users.FirstOrDefault(x => x.PhoneNumber.ToLower() == number.ToLower());

            //if (existUser == null)
            //{
            //    existUser = new AppUser
            //    {
            //        UserName = number,
            //        PhoneNumber = number,
            //        IsSubs = false,
            //        Status = true,

            //        isDeleted = false,
            //        CreatedTime = Convert.ToDateTime(DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss")),
            //        Email = $"user{new Random().Next(100000, 999999).ToString()}@gmail.com",
            //    };
            //    await _userManager.CreateAsync(existUser);
            //    await _userManager.AddToRoleAsync(existUser, "Member");

            //}
            if(number==null) { return BadRequest("nomre nuldir"); }


            var otp = new Random().Next(1000, 9999).ToString();
            //SmsService.Send(number, $"Sizin təsdiq kodunuz: {otp}");
            OtpStorage.Store(number, otp);

            return Ok( otp );


        }
        [HttpPost("verify-otp")]
        public async Task<IActionResult> VerifyOtp([FromBody] OtpVerifyRequest request)
        {
            try
            {
                if (string.IsNullOrEmpty(request.PhoneNumber) || string.IsNullOrEmpty(request.Otp))
                    return BadRequest("PhoneNumber və OTP boş ola bilməz");

                if (!OtpStorage.Validate(request.PhoneNumber, request.Otp))
                    return BadRequest("Yanlış kod");

                var user = await _userManager.Users.FirstOrDefaultAsync(u => u.PhoneNumber == request.PhoneNumber);
                if (user == null)
                {
                    user = new AppUser()
                    {
                        UserName = request.PhoneNumber,
                        PhoneNumber = request.PhoneNumber,
                        CustomerCode = null,
                        IsSubs = false,
                        Status = true,
                        FinCode = null,
                        isDeleted = false,
                        CreatedTime = DateTime.Now,
                        Email = $"user{new Random().Next(100000, 999999)}@gmail.com",
                    };
                    var result = await _userManager.CreateAsync(user);
                    if (!result.Succeeded)
                        return StatusCode(500, "User yaratmaq mümkün olmadı");

                    await _userManager.AddToRoleAsync(user, "Member");
                }

                var securityKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_config["Jwt:Key"]));
                var credentials = new SigningCredentials(securityKey, SecurityAlgorithms.HmacSha256);
                var roles = await _userManager.GetRolesAsync(user);
                var roleClaims = roles.Select(r => new Claim(ClaimTypes.Role, r)).ToList();

                var claims = new List<Claim>
        {
            new Claim("Email", user.Email),
            new Claim("UserRole", string.Join(",", roles)),
            new Claim("Phone", user.PhoneNumber),
            new Claim("Id", user.Id),

            new Claim("Subscribe", user.IsSubs.ToString())
        };
                claims.AddRange(roleClaims);

                var token = new JwtSecurityToken(
                    _config["Jwt:Issuer"],
                    _config["Jwt:Audience"],
                    claims,
                    expires: DateTime.Now.AddMinutes(120),
                    signingCredentials: credentials
                );

                return Ok(new { token = new JwtSecurityTokenHandler().WriteToken(token) });
            }
            catch (Exception ex)
            {
                Console.WriteLine(ex);
                return StatusCode(500, "Server error: " + ex.Message);
            }
        }


      
        [HttpPost("register")]
        public async Task<IActionResult> Register([FromForm]RegisterDto registerDto )
        {
            if(!ModelState.IsValid) return BadRequest(ModelState);
            var existUserWitEmail = await _userManager.FindByEmailAsync(registerDto.Email);
            if (existUserWitEmail != null) return BadRequest("Bu email adresle hesab movcuddur");
            var existUserWithFin = _context.Users.FirstOrDefault(p => p.FinCode == registerDto.FINCode);
            if (existUserWithFin != null) return BadRequest("Bu fin codla istifadeci movcuddur");
           
            AppUser user = new()
            {
                FullName = registerDto.FullName,
                UserName = registerDto.Email,
                isDeleted = false,
                IsSubs = false,
                Status = true,
                FinCode = registerDto.FINCode,
                CustomerCode = registerDto.CustomerCode,
                Email = registerDto.Email,
                PhoneNumber = registerDto.Phone,
                CreatedTime= Convert.ToDateTime(DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"))
             };
            var result = await _userManager.CreateAsync(user, registerDto.Password);
            if (!result.Succeeded) { return BadRequest(result.Errors); }
            await _userManager.AddToRoleAsync(user, "Member");
            string token = await _userManager.GenerateEmailConfirmationTokenAsync(user);
            string link = $"http://localhost:3000/Verify/{HttpUtility.UrlEncode(user.Email)}/{HttpUtility.UrlEncode(token)}";
           
            MailMessage mailMessage = new MailMessage();
            mailMessage.From = new MailAddress("ibrahimovnihad18@gmail.com", "Irshad Telecom");
            mailMessage.To.Add(new MailAddress(user.Email));
            mailMessage.Subject = "Veriyf Email";
            string verificationMessageBody = string.Empty;
            using (StreamReader fileStream = new StreamReader("wwwroot/Verification/VerificationEmail.html"))
            {
                verificationMessageBody = await fileStream.ReadToEndAsync();
            }
            verificationMessageBody = verificationMessageBody.Replace("{{link}}", link);
            verificationMessageBody = verificationMessageBody.Replace("{{userName}}", user.FullName);
            mailMessage.Body = verificationMessageBody;
            mailMessage.IsBodyHtml = true;
            SmtpClient smtpClient = new SmtpClient();
            smtpClient.Host = "smtp.gmail.com";
            smtpClient.Port = 587;
            smtpClient.EnableSsl = true; //sifreli elaqe qurmaq ucundur...
            smtpClient.Credentials = new NetworkCredential("ibrahimovnihad18@gmail.com", "scfe nnjk mmua ajll");
            smtpClient.Send(mailMessage);
            return Ok(StatusCodes.Status200OK);
        }
        [HttpGet("GetRoles")]
        public async Task<IActionResult> AddRoles()
        {
            await _roleManager.CreateAsync(new IdentityRole
            {
                Name = "Admin"
            });
            await _roleManager.CreateAsync(new IdentityRole
            {
                Name = "SuperAdmin"
            });
            await _roleManager.CreateAsync(new IdentityRole
            {
                Name = "Member"
            });
            return Ok();
        }
              
        
        [HttpPost("Verify/{email}/{token}")]
        public async Task<IActionResult> VerifyEmail(string email,string token)
        {
            var user = await _userManager.FindByEmailAsync(email);
            if (user == null) return BadRequest();
            await _userManager.ConfirmEmailAsync(user, token);
            user.EmailConfirmed = true;
            await _userManager.UpdateSecurityStampAsync(user);
            return Ok(StatusCodes.Status200OK);
        }


        [HttpPost("Login")]
        public async Task<IActionResult> Login([FromForm] LoginDto loginDto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            var existUser = await _userManager.FindByEmailAsync(loginDto.Email);
            if (existUser == null) return BadRequest("Bele istifadeci movcud deil");
            if (existUser.isDeleted) return BadRequest("Bele istifadeci movcud deil");
            else if (existUser.Status == false) return BadRequest("Istifadeci activ deil");
            else if (!existUser.EmailConfirmed) return BadRequest("Email addres activlesdirilmeyib");

            var result = await _signInManager.PasswordSignInAsync(existUser, loginDto.Password, true, true);
            if (result.IsLockedOut) return BadRequest("Istifadeci  bloklandi...");
            else if (!result.Succeeded) return BadRequest("Parol yanlisdir...Zehmet olmasa duzgun parol daxil edin");
            var securityKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_config["Jwt:Key"]));
            var credentials = new SigningCredentials(securityKey, SecurityAlgorithms.HmacSha256);

            var roles = await _userManager.GetRolesAsync(existUser);
            var roleClaims = roles.Select(r => new Claim(ClaimTypes.Role, r)).ToList();
            

            var claims = new List<Claim> {
                     new Claim("Username", existUser.UserName),
                     new Claim("Email", existUser.Email),
                     new Claim("UserRole", roles.ToString()),

                     new Claim("Id", existUser.Id),
                     new Claim("Subscribe",existUser.IsSubs.ToString())

              };
            claims.AddRange(roleClaims);
            var token = new JwtSecurityToken(_config["Jwt:Issuer"],
                _config["Jwt:Audience"],
                claims,
                expires: DateTime.Now.AddMinutes(120),
                signingCredentials: credentials);
            return Ok(new { token = new JwtSecurityTokenHandler().WriteToken(token) });

        }
        [HttpGet("GetById/{id}")]
        public async Task<IActionResult> GetUser(string? id)
        {
            if (id == null) return BadRequest("Id not found");
            var existUser = await _userManager.FindByIdAsync(id);
            if (existUser == null) return BadRequest("User not found");
            var returnUser= new ReturnUserDto()
            {
                Id=existUser.Id,
                FullName = existUser.FullName,
                Email=existUser.Email,
                PhoneNumber=existUser.PhoneNumber,
                CustomerCode=existUser.CustomerCode,
                FinCode=existUser.FinCode,
                
            };
            return Ok(returnUser);  
        }


        [HttpPost("updateAccountProfile")]
        public async Task<IActionResult> UpdateAccountProfile(UpdateAccountDto accountDto)
        {
            if(!ModelState.IsValid) { return BadRequest(ModelState); }
            var user = await _userManager.FindByIdAsync(accountDto.UserId);
            if (user == null) return BadRequest("User not found");
            user.UpdatedTime = Convert.ToDateTime(DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));
            user.UserName = accountDto.NameAndSurname;
            user.Email = accountDto.Email;
            user.FinCode = accountDto.FinCode;
            await _userManager.UpdateAsync(user);   
            await _context.SaveChangesAsync();
            return Ok("User update olundu");
        }


        [HttpDelete("deleteUser")]
        public async Task<IActionResult> DeleteUser(string? userId)
        {
            if (userId == null)
            {
                return BadRequest("Id nuldir");
            }
            var existUser=await _userManager.FindByIdAsync(userId);
            if (existUser == null) return BadRequest("User nuldir");
            await _userManager.DeleteAsync(existUser);
            await _context.SaveChangesAsync();
            return Ok("User silindi");
        }

        [HttpPost("logoutUser")]
        public async Task<IActionResult> Logout(string? userId)
        {
            if (userId == null)
            {
                return BadRequest("Id nuldir");
            }
            var existUser = await _userManager.FindByIdAsync(userId);
            if (existUser == null) return BadRequest("User nuldir");
            await _signInManager.SignOutAsync();
            return Ok("Ugurla cixildi sehifeden");
        }

      

    }
}
