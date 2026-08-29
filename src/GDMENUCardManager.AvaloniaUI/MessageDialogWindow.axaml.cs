using Avalonia.Controls;
using Avalonia.Interactivity;
using Avalonia.Markup.Xaml;
using System.Threading.Tasks;

namespace GDMENUCardManager
{
    public partial class MessageDialogWindow : Window
    {
        public string Message { get; }
        public bool IsYesNo { get; }

        public MessageDialogWindow()
        {
            InitializeComponent();
        }

        private MessageDialogWindow(string title, string text, bool isYesNo) : this()
        {
            Title = title;
            Message = text;
            IsYesNo = isYesNo;
            DataContext = this;
        }

        private void InitializeComponent()
        {
            AvaloniaXamlLoader.Load(this);
        }

        private void ButtonOk_Click(object sender, RoutedEventArgs e) => Close(true);
        private void ButtonYes_Click(object sender, RoutedEventArgs e) => Close(true);
        private void ButtonNo_Click(object sender, RoutedEventArgs e) => Close(false);

        public static Task ShowInfo(Window owner, string title, string text) =>
            new MessageDialogWindow(title, text, false).ShowDialog(owner);

        public static Task ShowError(Window owner, string title, string text) =>
            new MessageDialogWindow(title, text, false).ShowDialog(owner);

        public static Task<bool> ShowYesNo(Window owner, string title, string text) =>
            new MessageDialogWindow(title, text, true).ShowDialog<bool>(owner);
    }
}
