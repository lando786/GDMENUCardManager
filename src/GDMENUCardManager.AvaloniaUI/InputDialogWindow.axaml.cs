using Avalonia.Controls;
using Avalonia.Interactivity;
using Avalonia.Markup.Xaml;
using System.Threading.Tasks;

namespace GDMENUCardManager
{
    public partial class InputDialogWindow : Window
    {
        public string Value { get; set; }

        public InputDialogWindow()
        {
            InitializeComponent();
        }

        private InputDialogWindow(string title, string initialValue) : this()
        {
            Title = title;
            Value = initialValue;
            DataContext = this;
        }

        private void InitializeComponent()
        {
            AvaloniaXamlLoader.Load(this);
        }

        private void ButtonOk_Click(object sender, RoutedEventArgs e) => Close(true);
        private void ButtonCancel_Click(object sender, RoutedEventArgs e) => Close(false);

        public static async Task<string> Show(Window owner, string title, string initialValue)
        {
            var w = new InputDialogWindow(title, initialValue);
            var ok = await w.ShowDialog<bool>(owner);
            return ok ? w.Value?.Trim() : null;
        }
    }
}
