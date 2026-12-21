object Form1: TForm1
  Left = 0
  Top = 0
  Caption = #1047#1072#1076#1072#1095#1072' 2: '#1088#1072#1089#1087#1088#1077#1076#1077#1083#1077#1085#1080#1077' '#1084#1086#1083#1077#1082#1091#1083' '#1075#1072#1079#1072' '#1074' '#1086#1073#1098#1105#1084#1077' V0'
  ClientHeight = 685
  ClientWidth = 1013
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  TextHeight = 13
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 1013
    Height = 64
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitWidth = 998
    object edN: TLabeledEdit
      Left = 16
      Top = 26
      Width = 90
      Height = 21
      EditLabel.Width = 60
      EditLabel.Height = 13
      EditLabel.Caption = 'N ('#1084#1086#1083#1077#1082#1091#1083')'
      TabOrder = 0
      Text = '100'
    end
    object edP: TLabeledEdit
      Left = 120
      Top = 26
      Width = 90
      Height = 21
      EditLabel.Width = 42
      EditLabel.Height = 13
      EditLabel.Caption = 'p = V0/V'
      TabOrder = 1
      Text = '0.2'
    end
    object edM: TLabeledEdit
      Left = 224
      Top = 26
      Width = 90
      Height = 21
      EditLabel.Width = 78
      EditLabel.Height = 13
      EditLabel.Caption = 'M ('#1088#1077#1072#1083#1080#1079#1072#1094#1080#1081')'
      TabOrder = 2
      Text = '1000000'
    end
    object edSeed: TLabeledEdit
      Left = 328
      Top = 26
      Width = 90
      Height = 21
      EditLabel.Width = 53
      EditLabel.Height = 13
      EditLabel.Caption = #1047#1077#1088#1085#1086' '#1043#1057#1063
      TabOrder = 3
      Text = '12345'
    end
    object btnRun: TButton
      Left = 440
      Top = 22
      Width = 120
      Height = 30
      Caption = #1055#1086#1089#1090#1088#1086#1080#1090#1100
      Default = True
      TabOrder = 4
      OnClick = btnRunClick
    end
  end
  object memLog: TMemo
    Left = 0
    Top = 535
    Width = 1013
    Height = 150
    Align = alBottom
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = []
    ParentFont = False
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 1
    ExplicitTop = 522
    ExplicitWidth = 998
  end
  object Chart1: TChart
    Left = 0
    Top = 64
    Width = 1013
    Height = 471
    Title.Text.Strings = (
      #1043#1080#1089#1090#1086#1075#1088#1072#1084#1084#1072' '#1095#1080#1089#1083#1072' '#1084#1086#1083#1077#1082#1091#1083' k '#1074' '#1086#1073#1098#1105#1084#1077' V0')
    BottomAxis.Automatic = False
    BottomAxis.Title.Caption = 'k'
    LeftAxis.Automatic = False
    LeftAxis.Title.Caption = 'P(k), '#1095#1072#1089#1090#1086#1090#1072
    View3D = False
    Align = alClient
    TabOrder = 2
    ExplicitWidth = 998
    ExplicitHeight = 458
    DefaultCanvas = 'TGDIPlusCanvas'
    ColorPaletteIndex = 13
    object serMC: TBarSeries
      Legend.Text = #1052#1086#1085#1090#1077'-'#1050#1072#1088#1083#1086': '#1095#1072#1089#1090#1086#1090#1099
      LegendTitle = #1052#1086#1085#1090#1077'-'#1050#1072#1088#1083#1086': '#1095#1072#1089#1090#1086#1090#1099
      Marks.Visible = False
      Marks.OnTop = True
      SeriesColor = 6336752
      XValues.Name = 'X'
      XValues.Order = loAscending
      YValues.Name = 'Bar'
      YValues.Order = loNone
    end
    object serTh: TLineSeries
      Legend.Text = #1041#1080#1085#1086#1084#1080#1072#1083#1100#1085#1086#1077' P(k)'
      LegendTitle = #1041#1080#1085#1086#1084#1080#1072#1083#1100#1085#1086#1077' P(k)'
      SeriesColor = clRed
      Brush.BackColor = clDefault
      LinePen.Width = 2
      Pointer.InflateMargins = True
      Pointer.Style = psRectangle
      XValues.Name = 'X'
      XValues.Order = loAscending
      YValues.Name = 'Y'
      YValues.Order = loNone
    end
    object serNorm: TLineSeries
      Legend.Text = #1053#1086#1088#1084#1072#1083#1100#1085#1086#1077' '#1087#1088#1080#1073#1083#1080#1078#1077#1085#1080#1077
      LegendTitle = #1053#1086#1088#1084#1072#1083#1100#1085#1086#1077' '#1087#1088#1080#1073#1083#1080#1078#1077#1085#1080#1077
      SeriesColor = clGreen
      Brush.BackColor = clDefault
      LinePen.Style = psDash
      LinePen.Width = 2
      Pointer.InflateMargins = True
      Pointer.Style = psRectangle
      XValues.Name = 'X'
      XValues.Order = loAscending
      YValues.Name = 'Y'
      YValues.Order = loNone
    end
  end
end
