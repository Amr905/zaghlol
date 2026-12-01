using System.Net.Sockets;
using System.Security.Authentication;
using Npgsql;

namespace Zaghlol.Workers.Tests;

public class MigrationFailureTests
{
    [Theory]
    [InlineData("28P01", "password_rejected")]
    [InlineData("28000", "login_rejected")]
    [InlineData("42501", "permission_denied")]
    [InlineData("53300", "too_many_connections")]
    [InlineData("42P07", "sql_error")]
    [InlineData("XX000", "postgres_error")]
    public void PostgresErrorsMapToAReasonWord(string sqlState, string expected)
    {
        var ex = new PostgresException("synthetic", "FATAL", "FATAL", sqlState);
        Assert.Equal(expected, MigrationFailure.Reason(ex));
    }

    [Fact]
    public void InnerExceptionsDecideTheReason()
    {
        Assert.Equal("tls_failed", MigrationFailure.Reason(new NpgsqlException("x", new AuthenticationException("x"))));
        Assert.Equal("network_unreachable", MigrationFailure.Reason(new NpgsqlException("x", new SocketException(10060))));
        Assert.Equal("timeout", MigrationFailure.Reason(new NpgsqlException("x", new TimeoutException())));
        Assert.Equal("connection_failure", MigrationFailure.Reason(new NpgsqlException("x")));
        Assert.Equal("other", MigrationFailure.Reason(new InvalidOperationException("x")));
    }

    [Fact]
    public void EveryReasonFitsTheLogShape()
    {
        string[] states = ["28P01", "28000", "3D000", "3F000", "42501", "53300", "57P03", "08006", "42P01", "XX000"];
        foreach (var state in states)
        {
            Assert.Matches("^[a-z_:]{1,40}$", MigrationFailure.Reason(new PostgresException("s", "ERROR", "ERROR", state)));
        }
    }
}
