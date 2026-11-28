using System;
using System.Data.SqlClient;
using System.Text.RegularExpressions;
using System.Collections.Generic;
using System.IO;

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
            String conString = "Server = " + sqlServer + "; Database = " + database + "; Integrated Security = True; TrustServerCertificate = True;";
            SqlConnection con = connect_sql(conString);
            int bufferSize = 4096;
            Console.SetIn(new StreamReader(Console.OpenStandardInput(bufferSize), Console.InputEncoding, false, bufferSize));

            if (args.Length > 2)
            {
                query = args[2].Trim();
                Console.WriteLine("Query: " + query);
            }
            Console.WriteLine("Connection string: " + conString);
            if (query == "interactive")
            {
                Console.WriteLine("Entering interactive mode. Type your queries below:");
                while (true)
                {
                    Console.Write("> ");
                    query = Console.ReadLine();
                    if (query == "quit") break;
                    if (string.IsNullOrEmpty(query)) break;
                    execute_query(con, query);
                }
                Console.WriteLine("Exiting interactive mode.");
            }
            else {
                if (!string.IsNullOrEmpty(query))
                {
                    execute_query(con, query);
                }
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
            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                try
                {
                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        PrintTable(reader);
                    }
                }
                catch (Exception e)
                {
                    Console.WriteLine("Query execution failed: " + e.Message);
                }
            }
        }
        static void PrintTable(SqlDataReader reader)
        {
            int colCount = reader.FieldCount;
            if (colCount == 0) return;

            // 1. Capture headers and initialize column widths
            string[] headers = new string[colCount];
            int[] colWidths = new int[colCount];

            for (int i = 0; i < colCount; i++)
            {
                headers[i] = reader.GetName(i);
                colWidths[i] = headers[i].Length;
            }

            // 2. Buffer all rows and track the widest value per column
            var rows = new List<string[]>();
            while (reader.Read())
            {
                string[] row = new string[colCount];
                for (int i = 0; i < colCount; i++)
                {
                    string val = FormatValue(reader[i]);
                
                    row[i] = val;
                    if (val.Length > colWidths[i])
                        colWidths[i] = val.Length;
                }
                rows.Add(row);
            }

            // 3. Print Header
            PrintRow(headers, colWidths);

            // 4. Print Divider Line (e.g., ------+------+------)
            for (int i = 0; i < colCount; i++)
            {
                Console.Write(new string('-', colWidths[i]));
                if (i < colCount - 1) Console.Write("-+-");
            }
            Console.WriteLine();

            // 5. Print Rows
            foreach (var row in rows)
            {
                PrintRow(row, colWidths);
            }
        }

        static void PrintRow(string[] items, int[] widths)
        {
            for (int i = 0; i < items.Length; i++)
            {
                Console.Write(items[i].PadRight(widths[i]));
                if (i < items.Length - 1) Console.Write(" | ");
            }
            Console.WriteLine();
        }

        static string FormatValue(object value)
        {
            if (value == null || value == DBNull.Value)
                return "NULL";

            if (value is byte[] bytes)
                return bytes.Length == 0 ? "0x" : "0x" + BitConverter.ToString(bytes).Replace("-", "");

            return value.ToString().Replace("\r", " ").Replace("\n", " ");
        }

    }
}               
