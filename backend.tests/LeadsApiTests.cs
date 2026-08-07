using System.Net;
using System.Net.Http.Json;
using System.Text.Json;

namespace UpscaleLeads.Api.Tests;

public sealed class LeadsApiTests(CustomWebApplicationFactory factory)
    : IClassFixture<CustomWebApplicationFactory>
{
    private readonly HttpClient _client = factory.CreateClient();

    [Fact]
    public async Task GetAll_ReturnsSeededLeads()
    {
        var response = await _client.GetAsync("/api/leads");

        response.EnsureSuccessStatusCode();
        var leads = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.True(leads.GetArrayLength() >= 8);
    }

    [Fact]
    public async Task GetById_ReturnsLead_AndUnknownIdReturns404()
    {
        var found = await _client.GetAsync("/api/leads/1");
        var missing = await _client.GetAsync("/api/leads/999999");

        found.EnsureSuccessStatusCode();
        Assert.Equal(1, (await found.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("id").GetInt32());
        Assert.Equal(HttpStatusCode.NotFound, missing.StatusCode);
    }

    [Fact]
    public async Task CreateUpdateDelete_CompletesFullCrudFlow()
    {
        var create = await _client.PostAsJsonAsync("/api/leads", Payload(
            name: "Integration Test Lead",
            company: "Test Workshop",
            status: "New"));

        Assert.Equal(HttpStatusCode.Created, create.StatusCode);
        var created = await create.Content.ReadFromJsonAsync<JsonElement>();
        var id = created.GetProperty("id").GetInt32();
        Assert.NotNull(create.Headers.Location);

        var update = await _client.PutAsJsonAsync($"/api/leads/{id}", Payload(
            name: "Integration Test Lead",
            company: "Test Workshop Updated",
            status: "Qualified"));

        update.EnsureSuccessStatusCode();
        var updated = await update.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal("Test Workshop Updated", updated.GetProperty("company").GetString());
        Assert.Equal("Qualified", updated.GetProperty("status").GetString());

        var delete = await _client.DeleteAsync($"/api/leads/{id}");
        Assert.Equal(HttpStatusCode.NoContent, delete.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync($"/api/leads/{id}")).StatusCode);
    }

    [Fact]
    public async Task Search_MatchesNameOrCompany()
    {
        var response = await _client.GetAsync("/api/leads?search=cedar");

        response.EnsureSuccessStatusCode();
        var leads = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.NotEmpty(leads.EnumerateArray());
        Assert.All(leads.EnumerateArray(), lead =>
        {
            var searchable = $"{lead.GetProperty("name").GetString()} {lead.GetProperty("company").GetString()}";
            Assert.Contains("cedar", searchable, StringComparison.OrdinalIgnoreCase);
        });
    }

    [Fact]
    public async Task StatusFilter_ReturnsOnlyRequestedStatus()
    {
        var response = await _client.GetAsync("/api/leads?status=Won");

        response.EnsureSuccessStatusCode();
        var leads = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.NotEmpty(leads.EnumerateArray());
        Assert.All(leads.EnumerateArray(), lead =>
            Assert.Equal("Won", lead.GetProperty("status").GetString()));
    }

    [Fact]
    public async Task InvalidCreate_ReturnsValidationProblem()
    {
        var response = await _client.PostAsJsonAsync("/api/leads", new
        {
            name = "",
            company = "A",
            email = "not-an-email",
            phone = "12",
            status = "New"
        });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);
        var problem = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.True(problem.GetProperty("errors").EnumerateObject().Any());
    }

    [Fact]
    public async Task CombinedSearchAndStatusFilter_AreAppliedTogether()
    {
        var response = await _client.GetAsync("/api/leads?search=maya&status=Qualified");

        response.EnsureSuccessStatusCode();
        var leads = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Single(leads.EnumerateArray());
        Assert.Equal("Maya Haddad", leads[0].GetProperty("name").GetString());
    }

    [Fact]
    public async Task SwaggerDocument_IsAvailable()
    {
        var response = await _client.GetAsync("/swagger/v1/swagger.json");

        response.EnsureSuccessStatusCode();
        var document = await response.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal("Upscale Leads API", document.GetProperty("info").GetProperty("title").GetString());
    }

    private static object Payload(string name, string company, string status) => new
    {
        name,
        company,
        email = "integration.lead@example.com",
        phone = "+1 202 555 0199",
        status,
        lastContactDate = "2026-08-07"
    };
}
