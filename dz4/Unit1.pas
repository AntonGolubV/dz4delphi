unit Unit1;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  System.Math, System.Diagnostics,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  VclTee.TeEngine, VclTee.Series, VclTee.TeeProcs, VclTee.Chart, Vcl.Mask;

type
  TForm1 = class(TForm)
    pnlTop: TPanel;
    edN: TLabeledEdit;
    edP: TLabeledEdit;
    edM: TLabeledEdit;
    edSeed: TLabeledEdit;
    btnRun: TButton;
    memLog: TMemo;
    Chart1: TChart;
    serMC: TBarSeries;
    serTh: TLineSeries;
    serNorm: TLineSeries;
    procedure btnRunClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

{ ---------- теория: P(k) через рекурренту в логарифмах ---------- }
procedure BinomPMF(N: Integer; p: Double; out Prob: TArray<Double>);
var
  k: Integer;
  lq, lpq: Double;
  L: TArray<Double>;
begin
  SetLength(Prob, N + 1);
  for k := 0 to N do Prob[k] := 0;
  if p <= 0 then begin Prob[0] := 1; Exit; end;
  if p >= 1 then begin Prob[N] := 1; Exit; end;
  SetLength(L, N + 1);
  lq := Ln(1 - p);
  lpq := Ln(p) - lq;
  L[0] := N * lq;                          // ln P(0) = N ln(1-p)
  for k := 1 to N do
    L[k] := L[k - 1] + Ln((N - k + 1) / k) + lpq;
  for k := 0 to N do Prob[k] := Exp(L[k]);
end;

{ ---------- МК: сумма Бернулли с геометрическими пропусками ---------- }
function SampleK(N: Integer; p: Double): Integer;
var
  i: Integer;
  lq: Double;
begin
  if p <= 0 then Exit(0);
  if p >= 1 then Exit(N);
  if p > 0.5 then Exit(N - SampleK(N, 1 - p));   // считаем "непопадания"
  lq := Ln(1 - p);
  Result := 0;
  i := -1;
  while True do
  begin
    // число неудач до следующего успеха ~ Geom(p): floor(ln U / ln(1-p))
    Inc(i, 1 + Integer(Trunc(Ln(1 - Random) / lq)));
    if i >= N then Break;
    Inc(Result);
  end;
end;

{ ---------- критическое chi2 при alpha=0.05 (Уилсон–Хилферти) ---------- }
function Chi2Crit95(nu: Integer): Double;
var
  t, u: Double;
begin
  if nu < 1 then Exit(0);
  t := 2.0 / (9.0 * nu);
  u := 1 - t + 1.644854 * Sqrt(t);
  Result := nu * u * u * u;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  btnRunClick(nil);   // сразу построить контрольный случай
end;

procedure TForm1.btnRunClick(Sender: TObject);
var
  N, M, seed, k, i, kk, kMin, kMax, r, nu: Integer;
  p, mu, sig2, sig, s1, s2, sumP, maxdev, modeP: Double;
  e, o, pe, po, chi, ecrit, tmax: Double;
  Prob: TArray<Double>;
  cnt: TArray<Int64>;
  SW: TStopwatch;
  FS: TFormatSettings;
  verdict: string;
begin
  FS := TFormatSettings.Create('en-US');
  N := StrToIntDef(edN.Text, 100);
  p := StrToFloatDef(StringReplace(edP.Text, ',', '.', []), 0.2, FS);
  M := StrToIntDef(edM.Text, 1000000);
  seed := StrToIntDef(edSeed.Text, 12345);
  if (N < 1) or (N > 1000000) or (p < 0) or (p > 1) or (M < 0) then
  begin
    memLog.Lines.Text := 'Неверные параметры (1<=N<=1e6, 0<=p<=1, M>=0).';
    Exit;
  end;
  if M * (N * Min(p, 1 - p) + 1) > 5e8 then
  begin
    memLog.Lines.Text := 'Слишком много операций (~M*N*p). Уменьшите M или N.';
    Exit;
  end;

  RandSeed := seed;
  BinomPMF(N, p, Prob);
  mu := N * p;
  sig2 := N * p * (1 - p);
  sig := Sqrt(sig2);
  sumP := 0;
  for k := 0 to N do sumP := sumP + Prob[k];

  { --- Монте-Карло --- }
  SetLength(cnt, N + 1);
  for k := 0 to N do cnt[k] := 0;
  SW := TStopwatch.StartNew;
  for i := 1 to M do
  begin
    kk := SampleK(N, p);
    Inc(cnt[kk]);
  end;
  SW.Stop;

  { --- моменты выборки и max отклонение частот --- }
  s1 := 0; s2 := 0; maxdev := 0;
  for k := 0 to N do
  begin
    s1 := s1 + Double(k) * cnt[k];
    s2 := s2 + Double(k) * k * cnt[k];
    if M > 0 then maxdev := Max(maxdev, Abs(cnt[k] / M - Prob[k]));
  end;
  if M > 0 then begin s1 := s1 / M; s2 := s2 / M - s1 * s1; end;

  { --- chi2: жадное объединение групп до ожидания >= 5 --- }
  chi := 0; r := 0; e := 0; o := 0; pe := 0; po := 0;
  if M > 0 then
  begin
    for k := 0 to N do
    begin
      e := e + M * Prob[k];
      o := o + cnt[k];
      if e >= 5 then
      begin
        pe := e; po := o;
        chi := chi + Sqr(o - e) / e;
        Inc(r);
        e := 0; o := 0;
      end;
    end;
    if (e > 0) and (r > 0) then      // остаток хвоста - к последней группе
    begin
      chi := chi - Sqr(po - pe) / pe + Sqr(po + o - pe - e) / (pe + e);
      Dec(r);
    end;
  end;
  nu := r - 1;
  ecrit := Chi2Crit95(nu);
  if chi <= ecrit then verdict := 'согласуется (alpha=0.05)'
  else verdict := 'НЕ согласуется';

  { --- график: окно мода ± 5 sigma --- }
  kMin := Max(0, Trunc(mu - 5 * sig) - 1);
  kMax := Min(N, Trunc(mu + 5 * sig) + 2);
  serMC.Clear; serTh.Clear; serNorm.Clear;
  tmax := 0;
  for k := kMin to kMax do
  begin
    if M > 0 then serMC.AddXY(k, cnt[k] / M)
    else serMC.AddXY(k, Prob[k]);
    serTh.AddXY(k, Prob[k]);
    if sig2 > 0 then
      serNorm.AddXY(k, Exp(-Sqr(k - mu) / (2 * sig2)) / (Sqrt(2 * Pi) * sig));
    tmax := Max(tmax, Prob[k]);
  end;
  Chart1.BottomAxis.SetMinMax(kMin - 0.5, kMax + 0.5);
  Chart1.LeftAxis.SetMinMax(0, tmax * 1.15);
  if M = 0 then serMC.LegendTitle := 'Теория: P(k)'
  else serMC.LegendTitle := 'Монте-Карло: частоты';

  { --- протокол --- }
  kk := Min(N, Trunc((N + 1) * p));          // мода
  modeP := Prob[kk];
  memLog.Lines.BeginUpdate;
  memLog.Lines.Clear;
  memLog.Lines.Add(Format('N=%d  p=V0/V=%.4g  M=%d  seed=%d', [N, p, M, seed]));
  memLog.Lines.Add(Format(
    'Теория: <k>=%.4f  D=%.4f  sigma=%.4f  мода=%d  P(мода)=%.6f  sum P=%.9f',
    [mu, sig2, sig, kk, modeP, sumP]));
  if M > 0 then
  begin
    memLog.Lines.Add(Format(
      'МК:     <k>=%.4f  D=%.4f  (ожидание <k>: %.3f ± %.3f, 3sigma)',
      [s1, s2, mu, 3 * sig / Sqrt(M)]));
    memLog.Lines.Add(Format(
      'max|nu-P|=%.2e   (3sigma частоты у моды ~ %.2e)',
      [maxdev, 3 * Sqrt(modeP * (1 - modeP) / M)]));
    memLog.Lines.Add(Format(
      'chi2=%.2f  nu=%d  chi2_0.95=%.2f  ->  %s',
      [chi, nu, ecrit, verdict]));
  end
  else
    memLog.Lines.Add('M=0: построена только теоретическая гистограмма.');
  memLog.Lines.Add(Format('Время Монте-Карло: %.2f с', [SW.Elapsed.TotalSeconds]));
  memLog.Lines.EndUpdate;
end;

end.
