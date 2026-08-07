using UpscaleLeads.Api.Models;

namespace UpscaleLeads.Api.DTOs;

public static class LeadMappings
{
    public static LeadDto ToDto(this Lead lead) => new(
        lead.Id,
        lead.Name,
        lead.Company,
        lead.Email,
        lead.Phone,
        lead.Status,
        lead.LastContactDate,
        lead.CreatedAt,
        lead.UpdatedAt);

    public static void Apply(this Lead lead, LeadRequest request, DateTime now)
    {
        lead.Name = request.Name.Trim();
        lead.Company = request.Company.Trim();
        lead.Email = NormalizeOptional(request.Email);
        lead.Phone = NormalizeOptional(request.Phone);
        lead.Status = request.Status!.Value;
        lead.LastContactDate = (request.LastContactDate ?? now).Date;
        lead.UpdatedAt = now;
    }

    private static string? NormalizeOptional(string? value) =>
        string.IsNullOrWhiteSpace(value) ? null : value.Trim();
}
