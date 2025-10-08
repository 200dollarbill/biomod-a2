object Form2: TForm2
  Left = 0
  Top = 0
  Caption = 'Linear Prediction Model Processor'
  ClientHeight = 813
  ClientWidth = 1023
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  TextHeight = 15
  object Panel1: TPanel
    Left = 8
    Top = 8
    Width = 241
    Height = 797
    Align = alLeft
    BevelOuter = bvNone
    Caption = 'Panel1'
    ShowCaption = False
    TabOrder = 0
    object Label7: TLabel
      Left = 16
      Top = 16
      Width = 111
      Height = 15
      Caption = 'Jumlah Time Lag (P):'
    end
    object Label2: TLabel
      Left = 16
      Top = 328
      Width = 127
      Height = 15
      Caption = 'Predictor coefficient a[k]:'
    end
    object Label3: TLabel
      Left = 16
      Top = 216
      Width = 129
      Height = 15
      Caption = 'Mean Squared Error (MSE)'
      FocusControl = Edit3
    end
    object SpeedButton1: TSpeedButton
      Left = 16
      Top = 64
      Width = 209
      Height = 25
      Caption = '1. Load '#38' Plot Signal'
      OnClick = SpeedButton1Click
    end
    object SpeedButton5: TSpeedButton
      Left = 16
      Top = 95
      Width = 209
      Height = 25
      Caption = '2. Calculate Autocorrelation '#38' Rxx'
      OnClick = SpeedButton5Click
    end
    object SpeedButton8: TSpeedButton
      Left = 16
      Top = 126
      Width = 209
      Height = 25
      Caption = '3. Calculate Coefficients '#38' Error'
      OnClick = SpeedButton8Click
    end
    object SpeedButton10: TSpeedButton
      Left = 16
      Top = 157
      Width = 209
      Height = 25
      Caption = '4. Reconstruct Signal '#38' Evaluate'
      OnClick = SpeedButton10Click
    end
    object Edit1: TEdit
      Left = 16
      Top = 37
      Width = 121
      Height = 23
      TabOrder = 0
      Text = '4'
    end
    object ListBox2: TListBox
      Left = 16
      Top = 349
      Width = 209
      Height = 116
      ItemHeight = 15
      TabOrder = 1
    end
    object Edit3: TEdit
      Left = 16
      Top = 237
      Width = 209
      Height = 23
      ReadOnly = True
      TabOrder = 2
    end
  end
  object PageControl1: TPageControl
    Left = 249
    Top = 8
    Width = 766
    Height = 797
    ActivePage = tsCharts
    Align = alClient
    TabOrder = 1
    object tsCharts: TTabSheet
      Caption = 'Charts'
      object Label1: TLabel
        Left = 3
        Top = 3
        Width = 255
        Height = 15
        Caption = 'Recorded Signal, X(m) (Blue) and Exitator Signal, e(m) (Red)'
      end
      object Label6: TLabel
        Left = 3
        Top = 265
        Width = 158
        Height = 15
        Caption = 'Prediction Signal, x_baru(m)'
      end
      object Label5: TLabel
        Left = 387
        Top = 265
        Width = 83
        Height = 15
        Caption = 'Error Modelling'
      end
      object Chart1: TChart
        Left = 3
        Top = 24
        Width = 752
        Height = 235
        Title.Text.Strings = (
          'TChart')
        View3D = False
        TabOrder = 0
        DefaultCanvas = 'TGDIPlusCanvas'
        Color = clWhite
        SeriesList = <
          item
            Series = TLineSeries
            Brush.BackColor = clDefault
            Pointer.InflateMargins = True
            Pointer.Style = psRectangle
            XValues.DateTime = False
            XValues.Name = 'X'
            XValues.Multiplier = 1.000000000000000000
            XValues.Order = loNone
            YValues.DateTime = False
            YValues.Name = 'Y'
            YValues.Multiplier = 1.000000000000000000
            YValues.Order = loNone
          end
          item
            Series = TLineSeries
            Brush.BackColor = clDefault
            SeriesColor = clRed
            Pointer.InflateMargins = True
            Pointer.Style = psRectangle
            XValues.DateTime = False
            XValues.Name = 'X'
            XValues.Multiplier = 1.000000000000000000
            XValues.Order = loNone
            YValues.DateTime = False
            YValues.Name = 'Y'
            YValues.Multiplier = 1.000000000000000000
            YValues.Order = loNone
          end>
      end
      object Chart3: TChart
        Left = 3
        Top = 286
        Width = 378
        Height = 235
        Title.Text.Strings = (
          'TChart')
        View3D = False
        TabOrder = 1
        DefaultCanvas = 'TGDIPlusCanvas'
        Color = clWhite
        SeriesList = <
          item
            Series = TLineSeries
            Brush.BackColor = clDefault
            SeriesColor = clTeal
            Pointer.InflateMargins = True
            Pointer.Style = psRectangle
            XValues.DateTime = False
            XValues.Name = 'X'
            XValues.Multiplier = 1.000000000000000000
            XValues.Order = loNone
            YValues.DateTime = False
            YValues.Name = 'Y'
            YValues.Multiplier = 1.000000000000000000
            YValues.Order = loNone
          end>
      end
      object Chart4: TChart
        Left = 387
        Top = 286
        Width = 368
        Height = 235
        Title.Text.Strings = (
          'TChart')
        View3D = False
        TabOrder = 2
        DefaultCanvas = 'TGDIPlusCanvas'
        Color = clWhite
        SeriesList = <
          item
            Series = TLineSeries
            Brush.BackColor = clDefault
            SeriesColor = clFuchsia
            Pointer.InflateMargins = True
            Pointer.Style = psRectangle
            XValues.DateTime = False
            XValues.Name = 'X'
            XValues.Multiplier = 1.000000000000000000
            XValues.Order = loNone
            YValues.DateTime = False
            YValues.Name = 'Y'
            YValues.Multiplier = 1.000000000000000000
            YValues.Order = loNone
          end>
      end
    end
    object tsData: TTabSheet
      Caption = 'Data and Matrices'
      ImageIndex = 1
      object Label4: TLabel
        Left = 16
        Top = 16
        Width = 106
        Height = 15
        Caption = 'Auto-korelasi rxx[L]:'
      end
      object Label8: TLabel
        Left = 272
        Top = 16
        Width = 63
        Height = 15
        Caption = 'Rxx Matrix:'
      end
      object Label9: TLabel
        Left = 16
        Top = 336
        Width = 83
        Height = 15
        Caption = 'Error Signal e[m]:'
      end
      object Label10: TLabel
        Left = 272
        Top = 336
        Width = 101
        Height = 15
        Caption = 'Error Model Values:'
      end
      object ListBox1: TListBox
        Left = 16
        Top = 37
        Width = 241
        Height = 284
        ItemHeight = 15
        TabOrder = 0
      end
      object StringGrid1: TStringGrid
        Left = 272
        Top = 37
        Width = 473
        Height = 284
        ColCount = 5
        DefaultColWidth = 80
        FixedCols = 0
        RowCount = 5
        FixedRows = 0
        Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect]
        TabOrder = 1
      end
      object ListBox3: TListBox
        Left = 16
        Top = 357
        Width = 241
        Height = 396
        ItemHeight = 15
        TabOrder = 2
      end
      object ListBox4: TListBox
        Left = 272
        Top = 357
        Width = 241
        Height = 396
        ItemHeight = 15
        TabOrder = 3
      end
    end
  end
end