using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;

namespace Irshad_Telecom.Services
{
    public class FCMHelper
    {
        private readonly string _serverKey;

        public FCMHelper(string serverKey)
        {
            _serverKey = serverKey;
        }

        public async Task SendNotificationAsync(List<string> tokens, string title, string body)
        {
            if (tokens == null || tokens.Count == 0)
                return;

            using var client = new HttpClient();

            client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("key", _serverKey);
            client.DefaultRequestHeaders.TryAddWithoutValidation("Content-Type", "application/json");

            var payload = new
            {
                registration_ids = tokens,
                notification = new
                {
                    title = title,
                    body = body,
                    sound = "default"
                },
                priority = "high"
            };

            var json = JsonSerializer.Serialize(payload);
            var content = new StringContent(json, Encoding.UTF8, "application/json");

            var response = await client.PostAsync("https://fcm.googleapis.com/fcm/send", content);

            if (!response.IsSuccessStatusCode)
            {
                var error = await response.Content.ReadAsStringAsync();
                throw new Exception($"FCM Error: {error}");
            }
    }
    }
}
