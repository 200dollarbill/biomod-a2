unit Unit2;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.Buttons, Vcl.Grids,
  Vcl.ExtCtrls;

type
  TForm2 = class(TForm)
    Panel1: TPanel;
    SpeedButton1: TSpeedButton;
    Chart1: TChart;
    ListBox1: TListBox;
    SpeedButton5: TSpeedButton;
    StringGrid1: TStringGrid;
    SpeedButton8: TSpeedButton;
    ListBox2: TListBox;
    Chart2: TChart; // Chart2 is not used explicitly in your code snippets, but might be a placeholder or for other plots.
    SpeedButton10: TSpeedButton;
    Chart3: TChart;
    ListBox3: TListBox;
    Edit1: TEdit; // Assuming Edit1 is used for JumlahTimeLag
    Edit2: TEdit; // Placeholder for future use, if needed
    Edit3: TEdit; // Assuming Edit3 is used for MSE display
    Chart4: TChart;
    ListBox4: TListBox;
    Label1: TLabel; // For "Recorded Signal, X(m) Exitator Signal, e(m)" on Chart1
    Label2: TLabel; // For "Predictor coefficient a[k]:" on ListBox2
    Label3: TLabel; // For "Mean Squared Error (MSE)" on Edit3
    Label4: TLabel; // For "Auto-korelasi rxx[L]:" on ListBox1
    Label5: TLabel; // For "Error Modelling" on Chart4
    Label6: TLabel; // For "Prediction Signal, xbaru(m)" on Chart3
    // Add other components as per your form design based on the procedures below
    // Example: A Label for Edit1 to indicate "Jumlah Time Lag (P)"

    procedure FormCreate(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
    procedure SpeedButton5Click(Sender: TObject);
    procedure SpeedButton8Click(Sender: TObject);
    procedure SpeedButton10Click(Sender: TObject);
  private
    { Private declarations }
    File_name: TextFile; // Declare a TextFile variable for AssignFile
    filename: string;
    x: array of Real; // x[m] signal data
    Ndata: Integer; // Number of data points
    rxx: array of Real; // Auto-correlation values
    a: array of Real; // Predictor coefficients
    a_inv: array of Real; // Inverse of 'a' coefficients
    e: array of Real; // Error signal
    x_baru: array of Real; // Reconstructed signal
    error_model: array of Real; // Error model signal
    JumlahTimeLag: Integer; // P in the equations

    Matrix1: TMatrix; // For Rxx and its inverse
    Matrix2: TMatrix; // For rxx vector (used in multiplication)

  public
    { Public declarations }
  end;

var
  Form2: TForm2;

implementation