using UpscaleLeads.Api.Models;

namespace UpscaleLeads.Api.DTOs;

public sealed record LeadDto(
    int Id,
    string Name,
    string Company,
    string? Email,
    string? Phone,
    LeadStatus Status,
    DateTime LastContactDate,
    DateTime CreatedAt,
    DateTime UpdatedAt);
