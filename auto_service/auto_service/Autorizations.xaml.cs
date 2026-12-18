using Oracle.ManagedDataAccess.Client;
using System;
using System.Collections.Generic;
using System.Data;
using System.Text;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Shapes;

namespace auto_service
{

    public partial class Autorizations : Window
    {

        string connStr = "User Id=SYSTEM;Password=Kirmik_13;Data Source=localhost:1521/xepdb1";

        public Autorizations()
        {
            InitializeComponent();
        }
        private bool TestConnection()
        {
            try
            {
                using var conn = new OracleConnection(connStr);
                conn.Open();
                return true;
            }
            catch (OracleException ex)
            {
                MessageBox.Show($"Ошибка БД: {ex.Message}");
                return false;
            }
        }
    }
}

          
