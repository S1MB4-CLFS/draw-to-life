using System;
using System.Drawing;
using System.IO;
using System.Text;
using System.Threading;
using System.Windows.Forms;
using Microsoft.Web.WebView2.Core;
using Microsoft.Web.WebView2.WinForms;

[assembly: System.Reflection.AssemblyVersion("1.0.0.0")]
[assembly: System.Reflection.AssemblyProduct("Draw to Life")]
[assembly: System.Reflection.AssemblyTitle("Draw to Life")]

internal sealed class Studio : Form {
    const string Host = "drawtolife.invalid";
    const string Start = "https://drawtolife.invalid/index.html";
    readonly WebView2 web = new WebView2 { Dock = DockStyle.Fill };
    readonly string dataDir = Path.Combine(Environment.GetFolderPath(
        Environment.SpecialFolder.LocalApplicationData), "DrawToLife", "Gallery");
    [STAThread]
    static void Main() {
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);
        bool first;
        using (var mutex = new Mutex(true, @"Local\DrawToLifeStudio01", out first)) {
            if (!first) { MessageBox.Show("Draw to Life is already open.", "Draw to Life");return; }
            Application.Run(new Studio());
        }
    }
    Studio() {
        Text = "Draw to Life";
        Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath);
        StartPosition = FormStartPosition.CenterScreen;
        MinimumSize = new Size(380, 400);
        Size = new Size(1180, 820);
        BackColor = Color.FromArgb(233,245,255);
        Controls.Add(web);
        Shown += Initialize;
    }
    async void Initialize(object sender, EventArgs args) {
        try {
            var env = await CoreWebView2Environment.CreateAsync(null, dataDir);
            await web.EnsureCoreWebView2Async(env);
            var core = web.CoreWebView2;
            core.Settings.AreDefaultContextMenusEnabled = false;
            core.Settings.AreDevToolsEnabled = false;
            core.Settings.IsZoomControlEnabled = false;
            core.Settings.IsPinchZoomEnabled = false;
            core.Settings.IsStatusBarEnabled = false;
            core.SetVirtualHostNameToFolderMapping(Host, Path.Combine(Application.StartupPath, "studio"),
                CoreWebView2HostResourceAccessKind.Deny);
            core.NavigationStarting += (s,e) => e.Cancel = e.Uri != Start;
            core.NewWindowRequested += (s,e) => e.Handled = true;
            core.PermissionRequested += (s,e) => e.State = CoreWebView2PermissionState.Deny;
            core.WebMessageReceived += (s,e) => {
                if (e.Source != Start) return;
                string text = e.TryGetWebMessageAsString();
                // Return from the WebView event before showing a modal dialog.
                BeginInvoke((Action)(() => Export(text)));
            };
            core.Navigate(Start);
        } catch (WebView2RuntimeNotFoundException) {
            if (MessageBox.Show("Install Microsoft's WebView2 Runtime to open the studio. Open Microsoft's download page?",
                Text, MessageBoxButtons.YesNo) == DialogResult.Yes)
                System.Diagnostics.Process.Start("https://developer.microsoft.com/microsoft-edge/webview2/");
            Close();
        } catch (Exception ex) {
            MessageBox.Show("Could not open the studio. " + ex.Message, Text);
            Close();
        }
    }
    void Export(string message) {
        if (message == null || message.Length > 25*1024*1024) return;
        bool image = message.StartsWith("png\n", StringComparison.Ordinal);
        if (!image && !message.StartsWith("json\n", StringComparison.Ordinal)) return;
        using (var dialog = new SaveFileDialog()) {
            dialog.Title = image ? "Keep PNG" : "Back up all drawings";
            dialog.DefaultExt = image ? "png" : "json";
            dialog.Filter = image ? "PNG picture|*.png" : "Draw to Life backup|*.json";
            dialog.FileName = "Draw-to-Life-" + DateTime.Now.ToString("yyyyMMdd-HHmmss");
            dialog.InitialDirectory = Environment.GetFolderPath(Environment.SpecialFolder.MyPictures);
            if (dialog.ShowDialog(this) != DialogResult.OK) return;
            try {
                byte[] data = image ? Convert.FromBase64String(message.Substring(4))
                    : Encoding.UTF8.GetBytes(message.Substring(5));
                File.WriteAllBytes(dialog.FileName, data);
            } catch (Exception ex) { MessageBox.Show("Could not save the file. " + ex.Message, Text); }
        }
    }
}
