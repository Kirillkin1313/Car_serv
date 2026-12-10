using System.Data;
using System.Text;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Navigation;
using System.Windows.Shapes;

namespace auto_service
{
    
    public partial class Orders : Window
    {
        String connection = "Host=localhost;Port=5432;Database=postgres;Username=postgres;Password=postgres";
        int userId = 0;
        public Orders()
        {
            InitializeComponent();
        }

        public Orders(int userId)
        {
            this.userId = userId;
            InitializeComponent();
            LoadData();
        }

        private void LoadData()
        {
            if (userId != 0)
            {
                try
                {
                    using (NpgsqlConnection conn = new NpgsqlConnection(connection))
                    {
                        conn.Open();
                        string query = "SELECT complaint, fio_patient, phone, fio_employee, specialty, appointmetn_date FROM public.appointmets_v;";
                        NpgsqlDataAdapter da = new NpgsqlDataAdapter(query, conn);
                        DataTable dt = new DataTable();
                        da.Fill(dt);

                        AppointmentsGrid.ItemsSource = dt.DefaultView;
                        conn.Close();
                    }
                }
                catch (Exception ex)
                {
                    MessageBox.Show("Ошибка БД: " + ex.Message);
                }
            }
        }
    }
}

