using Microsoft.EntityFrameworkCore;
using UpscaleLeads.Api.Models;

namespace UpscaleLeads.Api.Data;

public sealed class LeadsDbContext(DbContextOptions<LeadsDbContext> options) : DbContext(options)
{
    public DbSet<Lead> Leads => Set<Lead>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        var lead = modelBuilder.Entity<Lead>();
        lead.Property(item => item.Name).HasMaxLength(100).IsRequired();
        lead.Property(item => item.Company).HasMaxLength(120).IsRequired();
        lead.Property(item => item.Email).HasMaxLength(254);
        lead.Property(item => item.Phone).HasMaxLength(30);
        lead.Property(item => item.Status).HasConversion<string>().HasMaxLength(20);
        lead.HasIndex(item => item.Status);
        lead.HasIndex(item => item.Name);
        lead.HasIndex(item => item.Company);
    }
}
