using System;
using System.Data.SqlClient;
using System.Text.RegularExpressions;

namespace SQL
{
    class Program
    {
        static void Main(string[] args)
        {
            if (args.Length < 2)
            {
                Console.WriteLine("Usage: SQL.exe <sqlServer> <database>");
                return;
            }

            String sqlServer = args[0];
            String database = args[1];
            String query = "";
            if (args.Length > 2)
            {
                query = args[2];
                Console.WriteLine("Query: " + query);
            }
            String conString = "Server = " + sqlServer + "; Database = " + database + "; Integrated Security = True; TrustServerCertificate = True;";
            SqlConnection con = connect_sql(conString);
            if (!string.IsNullOrEmpty(query))
            {
                execute_query(con, query);
            }
            con.Close();
        }

        static SqlConnection connect_sql(string connString)
        {
            SqlConnection con = new SqlConnection(connString);
            try
            {
              con.Open();
              Console.WriteLine("Auth success!");
            }
            catch
            {
              Console.WriteLine("Auth failed");
              Environment.Exit(0);
            }
            return con;            
        }

        static void parse_role(SqlDataReader reader, string query)
        {
            Console.WriteLine("Parsing role from query: " + query);
            string pattern = @"IS_SRVROLEMEMBER\s*\(\s*['""](?<role>[^'""]+)['""]\s*\)";
            Match match = Regex.Match(query, pattern);
            if (match.Success)
            {
                string rolename = match.Groups["role"].Value;                
                reader.Read();
                Int32 role = Int32.Parse(reader[0].ToString());
                if (role == 1)
                {
                    Console.WriteLine("User is a member of the " + rolename + " role.");                
                }
                else
                {
                    Console.WriteLine("User is not a member of the " + rolename + " role.");
                }
            }
        }

        static void execute_query(SqlConnection con, string query)
        {
            SqlCommand cmd = new SqlCommand(query, con);
            try
            {
                SqlDataReader reader = cmd.ExecuteReader();
                if (Regex.IsMatch(query, @"IS_SRVROLEMEMBER"))
                {
                    parse_role(reader, query);
                    return;
                }
                do {
                    while (reader.Read())
                    {
                        for (int i = 0; i < reader.FieldCount; i++)
                        {
                            Console.Write(reader[i] + "\t");
                        }
                        Console.WriteLine();
                    }
                } while (reader.NextResult());
                reader.Close();
            }
            catch (Exception e)
            {
                Console.WriteLine("Query execution failed: " + e.Message);
            }
        }
    }
}               
