using System;
using System.IO;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Text;
using System.Globalization;
using System.Windows.Forms;
using System.Reflection;
using System.Collections.Generic;
using System.Runtime.InteropServices;
[assembly: AssemblyTitle("NADIR")]
[assembly: AssemblyVersion("1.5.0.0")]

sealed class Wizard : Form {
    const string version="1.5.0";
    readonly List<Dictionary<string,string>> languages=new List<Dictionary<string,string>>();
    readonly ComboBox picker=new ComboBox();
    readonly CheckBox desktop=new CheckBox();
    readonly Button go=new Button(), quit=new Button();
    readonly PrivateFontCollection fonts=new PrivateFontCollection();
    readonly Image scene=Image.FromStream(Resource("scene"));
    readonly Color orange=Color.FromArgb(255,79,36);
    readonly Color dark=Color.FromArgb(9,17,29);
    readonly string mode;
    int result=0;
    static Stream Resource(string name){return Assembly.GetExecutingAssembly().GetManifestResourceStream(name);}
    static Font Ui(float size, bool bold){return new Font("Segoe UI",size,bold?FontStyle.Bold:FontStyle.Regular, GraphicsUnit.Pixel);}
    string L(string key){return languages[picker.SelectedIndex][key];}
    void SetUpButton(Button b, int x, int w, bool primary){
        b.SetBounds(x,433,w,56);
        b.FlatStyle=FlatStyle.Flat;
        b.FlatAppearance.BorderSize=0;
        b.BackColor=primary?orange:Color.FromArgb(33,48,66);
        b.ForeColor=Color.White;
        b.Font=Ui(primary?19:16,true);
        b.Cursor=Cursors.Hand;
        b.FlatAppearance.MouseOverBackColor=primary?Color.FromArgb(235,63,21):Color.FromArgb(56,74,96);
        Controls.Add(b);
    }
    void UpdateLabels(){
        go.Text=L(mode=="done"?"launch":mode=="remove"?"remove":"install");
        quit.Text=L("close");
        desktop.Text=L("shortcut");
        Invalidate();
    }
    Wizard(string step,string culture) {
        mode=step;
        Text="NADIR    /    "+version;
        Icon=Icon.ExtractAssociatedIcon(Application.ExecutablePath);
        ClientSize=new Size(904,540);
        AutoScaleMode=AutoScaleMode.None;
        FormBorderStyle=FormBorderStyle.FixedSingle;
        StartPosition=FormStartPosition.CenterScreen;
        MaximizeBox=false;
        DoubleBuffered=true;
        BackColor=dark;
        using(var stream=Resource("title")){
            var data=new BinaryReader(stream).ReadBytes((int)stream.Length);
            var ptr=Marshal.AllocCoTaskMem(data.Length);
            try {Marshal.Copy(data,0,ptr,data.Length);fonts.AddMemoryFont(ptr,data.Length);}
            finally {Marshal.FreeCoTaskMem(ptr);}
        }
        int index=1;
        using(var reader=new StreamReader(Resource("locales"))){
            var header=reader.ReadLine().Split('|');
            while(!reader.EndOfStream){
                string line=reader.ReadLine();
                if(String.IsNullOrWhiteSpace(line)) continue;
                var values=line.Split('|');
                var table=new Dictionary<string,string>();
                for(int i=0;i<header.Length;i++)table.Add(header[i],values[i]);
                if(values[0]==culture)index=languages.Count;
                languages.Add(table);
                picker.Items.Add(values[1]);
            }
        }
        picker.SetBounds(49,281,361,34);
        picker.DropDownStyle=ComboBoxStyle.DropDownList;
        picker.FlatStyle=FlatStyle.Flat;
        picker.Font=Ui(18,false);
        picker.BackColor=Color.FromArgb(30,44,63);
        picker.ForeColor=Color.White;
        picker.SelectedIndex=index;
        picker.SelectedIndexChanged+=delegate{UpdateLabels();};
        picker.Visible=mode=="install";
        Controls.Add(picker);
        desktop.SetBounds(49,324,440,40);
        desktop.Checked=true;
        desktop.Font=Ui(15,false);
        desktop.ForeColor=Color.White;
        desktop.BackColor=Color.Transparent;
        desktop.Visible=mode=="install";
        Controls.Add(desktop);
        SetUpButton(go,49,247,true);
        SetUpButton(quit,307,150,false);
        quit.Click+=delegate{Close();};
        go.Click+=delegate{result=mode=="install"?10+picker.SelectedIndex+(desktop.Checked?100:0):1;Close();};
        AcceptButton=go;
        CancelButton=quit;
        UpdateLabels();
    }
    void LabelAt(Graphics g,string value,int x,int y,int width,int h,float size,Color c,bool bold){
        using(var font=Ui(size,bold))
            TextRenderer.DrawText(g,value,font,new Rectangle(x,y,width,h),c,TextFormatFlags.NoPadding|TextFormatFlags.WordBreak|TextFormatFlags.NoPrefix);
    }
    protected override void OnPaintBackground(PaintEventArgs e){
        var g=e.Graphics;
        g.InterpolationMode=InterpolationMode.HighQualityBicubic;
        g.DrawImage(scene,new Rectangle(-6,0,960,540));
        using(var grad=new LinearGradientBrush(new Rectangle(0,0,905,540),dark,Color.Transparent,0f)){
            var mix=new ColorBlend(4);
            mix.Colors=new[]{dark,Color.FromArgb(244,dark),Color.FromArgb(32,dark),Color.FromArgb(0,dark)};
            mix.Positions=new[]{0f,.35f,.71f,1f};
            grad.InterpolationColors=mix;
            g.FillRectangle(grad,ClientRectangle);
        }
        using(var fade=new LinearGradientBrush(new Rectangle(0,319,904,223),Color.FromArgb(0,dark),Color.FromArgb(212,dark),90f))g.FillRectangle(fade,0,320,904,220);
        g.SmoothingMode=SmoothingMode.AntiAlias;
        using(var brush=new SolidBrush(orange))
            for(int i=0;i<3;i++){int x=49+i*11; g.FillPolygon(brush,new[]{new Point(x,61),new Point(x+7,61),new Point(x+15,43),new Point(x+8,43)});}
        LabelAt(g,"WINDOWS   x64     /     V "+version,104,42,320,30,14,Color.White,true);
        g.TextRenderingHint=TextRenderingHint.AntiAliasGridFit;
        using(var f=new Font(fonts.Families[0],95,FontStyle.Bold|FontStyle.Italic,GraphicsUnit.Pixel))
            g.DrawString("NADIR",f,Brushes.White,34,65);
        LabelAt(g,L("goal"),49,177,390,63,19,Color.White,true);
        if(mode=="install")LabelAt(g,L("language"),49,251,350,27,15,Color.FromArgb(114,240,255),true);
        else LabelAt(g,L(mode=="done"?"ready":"confirm"),49,256,410,104,24,Color.FromArgb(114,240,255),true);
        LabelAt(g,@"%LOCALAPPDATA%\Programs\NADIR",49,386,425,28,14,Color.FromArgb(202,218,237),false);
    }
    [STAThread] static int Main(string[] args){
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);
        var form=new Wizard(args.Length>0?args[0]:"install",args.Length>1?args[1]:CultureInfo.CurrentUICulture.TwoLetterISOLanguageName);
        if(args.Length>2 && args[2]=="preview"){
            form.ShowInTaskbar=false;
            form.Opacity=0;
            form.Show();
            Application.DoEvents();
            using(var bmp=new Bitmap(form.Width,form.Height)){
                form.DrawToBitmap(bmp,new Rectangle(Point.Empty,form.Size));
                bmp.Save("wizard-"+args[1]+".png",System.Drawing.Imaging.ImageFormat.Png);
            }
            return 0;
        }
        Application.Run(form);
        return form.result;
    }
}
