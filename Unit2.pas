unit Unit2;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.Buttons, Vcl.Grids,
  Vcl.ExtCtrls, Vcl.Series, Vcl.Chart, SDL_DMath;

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
    Chart2: TChart;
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
    // Example: Another StringGrid if StringGrid2 is needed (though not explicitly used in the provided snippets for StringGrid2.Cells)

    procedure FormCreate(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
    procedure SpeedButton5Click(Sender: TObject);
    procedure SpeedButton8Click(Sender: TObject);
    procedure SpeedButton10Click(Sender: TObject);
    // You might also need a button for displaying Error Modeling and MSE if they are not tied to SpeedButton10
    // Based on the document, these seem to be part of the flow after SpeedButton10
  private
    { Private declarations }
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

{$R *.dfm} // This links to your DFM file for Form2

procedure TForm2.FormCreate(Sender: TObject);
begin
  // Initialize dynamic arrays
  SetLength(x, 25000); // Assuming max 25000 data points, adjust as needed
  SetLength(rxx, 100); // Assuming max 100 time lags (P), adjust as needed
  SetLength(a, 100);
  SetLength(a_inv, 100);
  SetLength(e, 25000);
  SetLength(x_baru, 25000);
  SetLength(error_model, 25000);

  filename := '2_DataSuara.txt'; // Default filename

  // Initialize charts
  Chart1.Series[0].Clear; // Assuming Series1 for x[m] (recorded)
  Chart1.Series[1].Clear; // Assuming Series2 for e[m] (error from inverse filtering)
  Chart3.Series[0].Clear; // Assuming Series3 for x_baru[m] (linear prediction)
  Chart4.Series[0].Clear; // Assuming Series4 for error_model[m]

  // Set chart titles if you have them as Labels on the form
  if Assigned(Label1) then
    Label1.Caption := 'Recorded Signal, X(m) and Exitator Signal, e(m)';
  if Assigned(Label6) then
    Label6.Caption := 'Prediction Signal, x_baru(m)';
  if Assigned(Label5) then
    Label5.Caption := 'Error Modelling';

  // Set default value for JumlahTimeLag if Edit1 is used for it
  Edit1.Text := '5'; // Default P value
end;

procedure TForm2.SpeedButton1Click(Sender: TObject);
var
  i: integer;
  s: string; // For ListBox items, though not strictly needed here
begin
  // 1. Plotting the sample signal x(m)
  i := 0;
  // Clear previous data
  Chart1.Series[0].Clear; // Series1 is used for x[m]
  ListBox1.Clear; // Clear previous autocorrelation results

  try
    AssignFile(File_name, filename); // File_name is usually a global var for AssignFile, assuming filename is local/global string
    Reset(File_name);
    while not eof(File_name) do
    begin
      // Assuming the file contains two columns of data for x[i] x[i],
      // or just one column read into x[i]
      ReadLn(File_name, x[i]); // Read just one value per line for x[i]
      // If the file format is 'value value' as in the doc example, use:
      // ReadLn(File_name, x[i], x_dummy); // Read two values, use one if only x[i] is needed
      i := i + 1;
      if i > High(x) then // Prevent array out of bounds
      begin
        SetLength(x, i + 1000); // Dynamically increase array size
        // MessageDlg('Warning: Data array resized. Consider increasing initial size.', mtWarning, [mbOK], 0);
      end;
    end;
    Ndata := i; // The actual number of data points
  finally
    CloseFile(File_name);
  end;

  // Now, plot the read data
  for i := 0 to Ndata - 1 do
  begin
    Chart1.Series[0].AddXY(i, x[i]); // Series1 is Chart1.Series[0]
  end;
  ShowMessage(IntToStr(Ndata) + ' data points loaded from ' + filename);
end;

procedure TForm2.SpeedButton5Click(Sender: TObject);
var
  L, n: integer;
  sum: real;
  s: string;
  UkuranMatrik1: Integer; // P
  i, k: Integer;
begin
  // 2. The auto-correlation value is obtained for x(m)
  ListBox1.Clear; // Clear previous results
  if Assigned(Label4) then
    Label4.Caption := 'Auto-korelasi rxx[L]:';

  try
    JumlahTimeLag := StrToInt(Edit1.Text);
  except
    on E: Exception do
    begin
      ShowMessage('Invalid number for "Jumlah Time Lag": ' + E.Message);
      Exit;
    end;
  end;

  SetLength(rxx, JumlahTimeLag + 1); // rxx[0] to rxx[JumlahTimeLag]

  for L := 0 to JumlahTimeLag do
  begin
    sum := 0.0;
    for n := 0 to Ndata - 1 do
    begin
      if (n - L >= 0) and (n < Ndata) then // Ensure valid index for x[n-L]
      begin
        sum := sum + x[n] * x[n - L];
      end;
    end;
    rxx[L] := sum;
    // The document shows rxx[-L]:=rxx[L]; this implies symmetry,
    // but in practice, we usually only calculate for L >= 0.
    // If you need negative L for some matrix construction, handle it carefully.

    // Display in ListBox1
    s := FormatFloat('0.00000', rxx[L]);
    ListBox1.Items.Add('rxx[' + IntToStr(L) + '] = ' + s);
  end;

  // 3. The Matrix of Rxx is formed
  UkuranMatrik1 := JumlahTimeLag; // This is P
  Matrix1.Resize(UkuranMatrik1, UkuranMatrik1); // Matrix1.Resize(Col,Row)

  // Clear StringGrid1
  StringGrid1.ColCount := UkuranMatrik1;
  StringGrid1.RowCount := UkuranMatrik1;
  for i := 0 to UkuranMatrik1 - 1 do
    for k := 0 to UkuranMatrik1 - 1 do
      StringGrid1.Cells[k, i] := ''; // Clear previous content

  for i := 0 to UkuranMatrik1 - 1 do // Loop for rows (0 to P-1)
  begin
    for k := 0 to UkuranMatrik1 - 1 do // Loop for columns (0 to P-1)
    begin
      // The matrix element is Rxx[i,k] = rxx[|i-k|]
      // Document's indexing: Matrix1.Elem[i,k] := rxx[(i-1)-(k-1)]
      // Which means for 0-based: Matrix1.Elem[row, col] := rxx[abs(row-col)]
      Matrix1.Elem[i, k] := rxx[Abs(i - k)];

      s := FormatFloat('0.00000', Matrix1.Elem[i, k]);
      StringGrid1.Cells[k, i] := s; // StringGrid.Cells[Col, Row]
    end;
  end;

  // 4. Next, find the inverse matrix Rxx
  // Assuming StringGrid2 exists on your form if you want to display the inverse matrix
  // For now, we just compute it.
  try
    Matrix1.Invert; // Invert the matrix in place
    ShowMessage('Rxx matrix formed and inverted.');

    // If you have a StringGrid2, you can display the inverse matrix
    (*
    StringGrid2.ColCount := UkuranMatrik1;
    StringGrid2.RowCount := UkuranMatrik1;
    for i := 0 to UkuranMatrik1 - 1 do
      for k := 0 to UkuranMatrik1 - 1 do
      begin
        s := FormatFloat('0.000000000', Matrix1.Elem[i, k]); // More precision for inverse
        StringGrid2.Cells[k, i] := s;
      end;
    *)

  except
    on E: Exception do
      ShowMessage('Error in matrix inversion: ' + E.Message);
  end;
end;

procedure TForm2.SpeedButton8Click(Sender: TObject);
var
  i, k: integer;
  s: string;
  UkuranMatrik2: Integer; // P, same as JumlahTimeLag
  HasilKaliMatrik: Real;
begin
  // 5. The predictor coefficient value (a) is obtained
  ListBox2.Clear; // Clear previous results
  if Assigned(Label2) then
    Label2.Caption := 'Predictor coefficient a[k]:';

  UkuranMatrik2 := JumlahTimeLag; // P

  // Matrix2 will hold the rxx vector [rxx[1], rxx[2], ..., rxx[P]]
  // For matrix multiplication, it needs to be a column vector or row vector depending on the multiplication
  // Here, it's (Rxx^-1) * rxx_vector, where rxx_vector is a column vector of rxx[1] to rxx[P]
  Matrix2.Resize(UkuranMatrik2, 1); // P rows, 1 column

  for i := 0 to UkuranMatrik2 - 1 do
  begin
    // Fill Matrix2 with rxx[1] to rxx[P]
    // Note: rxx array is 0-indexed, so rxx[i+1] corresponds to the (i+1)th element for calculation
    if (i + 1) < Length(rxx) then
      Matrix2.Elem[i, 0] := rxx[i + 1];
    else
      Matrix2.Elem[i, 0] := 0; // Handle cases where P > available rxx values
  end;

  SetLength(a, UkuranMatrik2); // Predictor coefficients a[0] to a[P-1]

  // Perform matrix multiplication: a = Matrix1 (Rxx^-1) * Matrix2 (rxx vector)
  // This will be (P x P) * (P x 1) resulting in a (P x 1) vector
  // The code snippet directly calculates a[i] based on Matrix1.Elem[k,i] * rxx[k]
  // This looks like it's calculating a[i] = sum_k (Rxx_inv[k,i] * rxx[k]) for rxx_k as a row vector
  // Let's adapt to the provided code logic:
  for i := 0 to UkuranMatrik2 - 1 do // Outer loop for each 'a' coefficient
  begin
    HasilKaliMatrik := 0.0;
    for k := 0 to UkuranMatrik2 - 1 do // Inner loop for summation
    begin
      // Document's code: HasilKaliMatrik := HasilKaliMatrik + (Matrix1.Elem[k,i] * rxx[k]);
      // This implies: a[i] = Sum_k (Rxx_inv[k,i] * rxx[k])
      // Where rxx[k] here seems to be rxx[k+1] (for the vector Rxx[1]..Rxx[P])
      // Using rxx[k+1] for the vector elements, and Matrix1.Elem[k,i] for Rxx_inv[row,col]
      if (k + 1) < Length(rxx) then
        HasilKaliMatrik := HasilKaliMatrik + (Matrix1.Elem[i, k] * rxx[k + 1]);
    end;
    a[i] := HasilKaliMatrik; // Store the calculated predictor coefficient

    // Display in ListBox2
    s := FormatFloat('0.00000', a[i]);
    ListBox2.Items.Add('a[' + IntToStr(i + 1) + '] = ' + s); // Display a[1] to a[P]
  end;
  ShowMessage('Predictor coefficients calculated.');

  // 6. Next, find the error value e(m) using the inverse filtering
  // Initialize a_inv: a_inv[0] = 1, a_inv[1] = -a[0], a_inv[2] = -a[1], etc.
  SetLength(a_inv, UkuranMatrik2 + 1);
  a_inv[0] := 1.0;
  for i := 0 to UkuranMatrik2 - 1 do
  begin
    a_inv[i + 1] := -a[i];
  end;

  Chart1.Series[1].Clear; // Assuming Series2 for e[m] (error signal)
  ListBox3.Clear;
  // If you have a label for ListBox3
  // LabelForListBox3.Caption := 'Error signal e[m]:';

  for i := 0 to Ndata - 1 do // Loop through all data points
  begin
    e[i] := 0.0;
    // e(m) = x(m) + sum_k (-ak * x(m-k)) from k=1 to P
    // This is equivalent to sum_k (a_inv[k] * x[m-k]) where a_inv[0]=1, a_inv[k]=-a[k]
    e[i] := x[i] * a_inv[0]; // x(m) * 1

    for k := 1 to UkuranMatrik2 do // Iterate for -a_k * x(m-k)
    begin
      if (i - k >= 0) and (i - k < Ndata) then
      begin
        e[i] := e[i] + (a_inv[k] * x[i - k]);
      end;
    end;
    Chart1.Series[1].AddXY(i, e[i]); // Add to Series2 for display
    s := FormatFloat('0.00000', e[i]);
    ListBox3.Items.Add('e[' + IntToStr(i) + '] = ' + s);
  end;
  ShowMessage('Error signal e(m) calculated and plotted.');
end;


procedure TForm2.SpeedButton10Click(Sender: TObject);
var
  i, k: integer;
  sum2: real;
  s, s1: string;
begin
  // 7. Next, the signal result from linear prediction is obtained (x_baru)
  Chart3.Series[0].Clear; // Series3 for x_baru[m]
  ListBox3.Clear; // Clear previous error signal, if necessary, or use a new ListBox for x_baru

  // x_baru(m) = sum_k (a_k * x(m-k)) + e(m) from k=1 to P
  for i := 0 to Ndata - 1 do
  begin
    sum2 := 0.0;
    for k := 1 to JumlahTimeLag do
    begin
      if (i - k >= 0) and (i - k < Ndata) then
      begin
        // Note: a array is 0-indexed, so a[k-1] corresponds to a_k
        sum2 := sum2 + (a[k - 1] * x[i - k]);
      end;
    end;
    // Add the error signal e(m)
    x_baru[i] := sum2 + e[i];
    Chart3.Series[0].AddXY(i, x_baru[i]);
    // You might want to add x_baru to a listbox, if needed
    // s := FormatFloat('0.00000', x_baru[i]);
    // ListBoxXBaru.Items.Add('x_baru[' + IntToStr(i) + '] = ' + s);
  end;
  ShowMessage('Linear prediction signal x_baru(m) calculated and plotted.');

  // 8. Calculating the error model with the equation : x(m) – x(m)baru
  Chart4.Series[0].Clear; // Series4 for error_model[m]
  ListBox4.Clear;
  // If you have a label for ListBox4
  // LabelForListBox4.Caption := 'Error model x(m) - x_baru(m):';

  for i := 0 to Ndata - 1 do
  begin
    error_model[i] := Abs(x[i] - x_baru[i]); // absolute difference
    Chart4.Series[0].AddXY(i, error_model[i]);
    s1 := FormatFloat('0.00000', error_model[i]);
    ListBox4.Items.Add('err_model[' + IntToStr(i) + '] = ' + s1);
  end;
  ShowMessage('Error model x(m) - x_baru(m) calculated and plotted.');

  // 9. Error evaluation with Mean Squared Error :
  var
    sse: Real; // Sum of Squared Errors
    mse: Real; // Mean Squared Error
  begin
    sse := 0.0;
    for i := 0 to Ndata - 1 do
    begin
      sse := sse + Sqr(x[i] - x_baru[i]);
    end;
    // N-1 in the formula (Ndata - 1)
    if Ndata > 1 then
      mse := sse / (Ndata - 1)
    else
      mse := sse; // Handle case for Ndata = 0 or 1
    Edit3.Text := FormatFloat('0.00000000', mse);
    ShowMessage('Mean Squared Error (MSE) calculated: ' + Edit3.Text);
  end;
end;

end.