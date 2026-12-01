using System.Net.Sockets;
using System.Security.Authentication;
using Npgsql;

namespace Zaghlol.Workers;

/// <summary>
/// Turns a failed migration into a short reason word for the deploy log. The log allow-list drops free text, and driver
/// messages can carry connection details, so the reason comes from the exception type and SQLSTATE only.
/// </summary>
public static class MigrationFailure
{
    /// <summary>A word of the log's <c>reason</c> shape (<c>^[a-z_:]{1,40}$</c>).</summary>
    public static string Reason(Exception exception)
    {
        ArgumentNullException.ThrowIfNull(exception);
        for (var e = exception; e is not null; e = e.InnerException)
        {
            switch (e)
            {
                case PostgresException pg:
                    return pg.SqlState switch
                    {
                        "28P01" => "password_rejected",
                        "28000" => "login_rejected",
                        "3D000" => "database_not_found",
                        "3F000" => "schema_not_found",
                        "42501" => "permission_denied",
                        "53300" => "too_many_connections",
                        "57P03" => "server_starting",
                        _ when pg.SqlState.StartsWith("08", StringComparison.Ordinal) => "connection_failure",
                        _ when pg.SqlState.StartsWith("42", StringComparison.Ordinal) => "sql_error",
                        _ => "postgres_error",
                    };
                case AuthenticationException:
                    return "tls_failed";
                case SocketException:
                    return "network_unreachable";
                case TimeoutException:
                case OperationCanceledException:
                    return "timeout";
            }
        }

        return exception is NpgsqlException ? "connection_failure" : "other";
    }
}
