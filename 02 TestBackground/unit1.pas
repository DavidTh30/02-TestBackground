unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, FileUtil, Forms, Controls, Graphics, StdCtrls,
  ExtCtrls, EpikTimer, BGRABitmap, BGRABitmapTypes, LCLIntf;

  type
  Mouse_Even = record
    MouseDown: Boolean;
    MouseStatusDown: Boolean;
    X: Integer;
    Y: Integer;
    Current_Timer1: Integer;
    Current_Timer2: Integer;
    SetPointTimer1: Integer;
    SetPointTimer2: Integer;
  end;

type

  { TForm1 }

  TForm1 = class(TForm)
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    Button5: TButton;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    PaintBox2: TPaintBox;
    PaintBox3: TPaintBox;
    PaintBox4: TPaintBox;
    PaintBox5: TPaintBox;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure Button5Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure PaintBox2MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure PaintBox2MouseLeave(Sender: TObject);
    procedure PaintBox2MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure PaintBox2MouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
  private
    { private declarations }
  public
    { public declarations }
    procedure MainLoop();
  end;

var
  Form1: TForm1;
  timer_: TEpikTimer;
  Run_:Boolean;
  Speed_frame:Extended;
  Background_: TBGRABitmap;
  bmp, bmp2: TBGRABitmap;
  Grid_:TPOINT;
  c: TBGRAPixel;
  Trect_:Trect;
  Mouse_:Mouse_Even;
  Positioning,BackgroundSpeed:integer;
  Po1: array[0..500] of Extended;
  Po2:integer;
  ReplaceBMP: TBGRABitmap;
  ZoomReplaceBMP: TBGRABitmap;
  IsOneSec,IsOneFrame:Boolean;

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1.MainLoop();
//Use Case 1 disable case 2; design for running one program only
//Use Case 2 disable case 2; design for Share CUP to other program

//Case 1 at 50F/S Maximum: 21000000 line/Sec;  Minimum: 17000000 Line/Sec;  400000 Line/Frame
//Case 2 at 50F/S Maximum: 700000 line/Sec;  Minimum: 500000 Line/Sec;  13000 Line/Frame

//const
//IO : array[0..1] of char = ('0','1');
var
  Frame_:integer;
  Line_:integer;
  Timer_before:Extended;
  i:integer;
  ProcessWait:integer;

begin
  if Not Run_ then
  begin
    Run_:=True;
    Timer_before:=0;
    Frame_:=0;
    Line_:=0;
    timer_.Clear;
    timer_.Start;
    ProcessWait:=1;
    IsOneSec:=False;
    IsOneFrame:=False;
    BackgroundSpeed:=0;

    while Run_ do
    begin

      i:=0;
      //application.ProcessMessages; //Work one program only   Case 1.

      //Run your program here

      Trect_.TopLeft.x:=BackgroundSpeed;
      Trect_.TopLeft.y:=0;
      Trect_.BottomRight.x:=PaintBox2.Width;
      Trect_.BottomRight.y:=PaintBox2.Height;
      Background_.PutImagePart(0,0,Background_,Trect_,dmDrawWithTransparency);

      Trect_.TopLeft.x:=Positioning;
      Trect_.TopLeft.y:=0;
      Trect_.BottomRight.x:=Positioning+1;
      Trect_.BottomRight.y:=bmp2.Height;
      c := ColorToBGRA(rgb(255,50,0));
      Background_.PutImagePart(PaintBox2.Width-1,0,bmp2,Trect_,dmDrawWithTransparency);

      bmp2.Draw(PaintBox3.Canvas,0,0,True);

      ReplaceBMP.PutImagePart(0,0,bmp2,Trect_,dmDrawWithTransparency);
      ReplaceBMP.Draw(PaintBox4.Canvas,0,0,True);

      ZoomReplaceBMP:=ReplaceBMP.Resample((Grid_.X)*15, PaintBox4.Height) as TBGRABitmap;     //stretch
      ZoomReplaceBMP.Draw(PaintBox5.Canvas,0,0,True);
      ZoomReplaceBMP.FreeReference;


      bmp.PutImage(0,0,Background_,dmDrawWithTransparency);


      //Any text information here
      c := ColorToBGRA(rgb(255,255,255));
      bmp.FontHeight:=15;
      bmp.TextOut(220,(bmp.FontFullHeight*0)+5,'PaintBox2.Width,Grid_.X='+IntToStr(PaintBox2.Width)+','+IntToStr((Grid_.X)),c);
      bmp.TextOut(220,(bmp.FontFullHeight*1)+5,'M_x='+IntToStr(Mouse_.X)+' M_y='+IntToStr(Mouse_.Y),c);
      bmp.TextOut(220,(bmp.FontFullHeight*2)+5,'PaintBox2.Width/Grid_.X='+FloatToStr((PaintBox2.Width/(Grid_.X))),c);
      bmp.TextOut(220,(bmp.FontFullHeight*3)+5,'PaintBox2.Width/(Grid_.X+1)='+FloatToStr((PaintBox2.Width/(Grid_.X+1))),c);
      bmp.TextOut(220,(bmp.FontFullHeight*4)+5,'Round(PaintBox2.Width/(Grid_.X+1))='+IntToStr(Round(PaintBox2.Width/(Grid_.X+1))),c);
      bmp.TextOut(220,(bmp.FontFullHeight*5)+5,'(PaintBox2.Width/(Grid_.X+1)+1)='+FloatToStr((PaintBox2.Width/(Grid_.X+1))+1),c);
      bmp.TextOut(220,(bmp.FontFullHeight*6)+5,'Round((PaintBox2.Width/(Grid_.X+1))+1)='+IntToStr(Round(PaintBox2.Width/(Grid_.X+1)+1)),c);
      bmp.TextOut(220,(bmp.FontFullHeight*7)+5,'Positioning='+IntToStr(Positioning)+' Place='+IntToStr(PaintBox2.Width-(PaintBox2.Width mod Trect_.BottomRight.x))+' Trect_.x='+IntToStr(Trect_.BottomRight.x),c);
      bmp.TextOut(220,(bmp.FontFullHeight*8)+5,'PaintBox2.Width mod Trect_.x='+IntToStr(PaintBox2.Width mod Trect_.BottomRight.x),c);
      bmp.TextOut(220,(bmp.FontFullHeight*9)+5,'bmp2.Width='+IntToStr(bmp2.Width),c);
      bmp.TextOut(220,(bmp.FontFullHeight*10)+5,'PaintBox2.Width-(PaintBox2.Width mod Trect_.x)='+IntToStr((PaintBox2.Width-(PaintBox2.Width mod Trect_.BottomRight.x))),c);
      bmp.TextOut(5,(bmp.FontFullHeight*0)+5,'Total grid cycle='+IntToStr(Po2),c);
      for i := 0 to 20 do
      begin
       if Po1[i] > 0 then bmp.TextOut(5,20+(i*15),'Point'+IntToStr(i)+'='+FloatToStr(Po1[i]),c);
      end;
      for i := 21 to 40 do
      begin
       if Po1[i] > 0 then bmp.TextOut(90,20+((i-21)*15),'Point'+IntToStr(i)+'='+FloatToStr(Po1[i]),c);
      end;
      //bmp.TextOut(350,(bmp.FontFullHeight*11)+5,'PaintBox w*h= '+IntToStr(PaintBox2.Width)+'*'+IntToStr(PaintBox2.Height),c);
      //bmp.TextOut(350,(bmp.FontFullHeight*12)+5,'Distance = '+ FloatToStr(Distance_.Distance),c);
      //bmp.TextOut(350,(bmp.FontFullHeight*13)+5,'Touch = '+ Distance_.Message,c);
      //bmp.TextOut(350,(bmp.FontFullHeight*14)+5,'Mouse.Current_Timer1 = '+IntToStr(Mouse_.Current_Timer1),c);
      BackgroundSpeed:=0;

      //Render here
      if IsOneFrame then
      begin
        bmp.Draw(PaintBox2.Canvas,0,0,True);
        IsOneFrame:=False;
      end;

      //bmp2.Draw(PaintBox3.Canvas,0,0,True);

      //Clear your hardware here

      //application.StopOnException:=false;
      //if not application.StopOnException then
      if ((timer_.Elapsed -Timer_before >= Speed_frame) and (Run_)) then
      begin
        //Manage your timer here
        IsOneFrame:=True;
        Timer_before:=timer_.Elapsed;
        if timer_.Elapsed >= 1 then
        begin
          IsOneSec:=True;
          timer_.Stop;
          Timer_before:=0;
          timer_.Clear;
          timer_.Start;
        end;

        //If your hardware active then code hear
        //.
        //.

        //Moving object code hear
        Frame_:=Frame_+1;
        BackgroundSpeed:=1;
        Positioning:=Positioning+1;
        if Positioning = (bmp2.Width) then Positioning :=0;

        //Run_:=not Run_; //For run only 1 cycle
      end;

      //Clear something and do some other status here
      Line_:=Line_+1;
      if IsOneSec then
      begin
        //FramePerSec:=Frame_;
        //LineLeftOver:=Line_;
        Frame_:=0;
        Line_:=0;
        IsOneSec:=False;
      end;

     for i:=1 to ProcessWait do
        application.ProcessMessages; //Share CUP  Case 2
    end;

    If not Run_ then  timer_.Stop;
  end;
end;

procedure TForm1.FormCreate(Sender: TObject);
var
  i, i2, i3:integer;
begin
  Speed_frame:=0.02;
  timer_ := TEpikTimer.Create(nil);
  Run_:=False;

  Mouse_.MouseDown:=False;
  Mouse_.MouseStatusDown:=False;
  Mouse_.Current_Timer1:=0;
  Mouse_.Current_Timer2:=0;
  Mouse_.SetPointTimer1:=2;
  Mouse_.SetPointTimer2:=30;

  Grid_.X:=26;
  Grid_.y:=15;

  if Grid_.X<0 then Grid_.X:=0;
  if Grid_.Y<0 then Grid_.Y:=0;

  Background_ := TBGRABitmap.Create(PaintBox2.Width,PaintBox2.Height, ColorToBGRA($00000000));//clForeground //clBtnFace  //clWindow //ColorToBGRA(rgb(255,255,255))
  bmp := TBGRABitmap.Create(PaintBox2.Width,PaintBox2.Height, ColorToBGRA($00CCCCCC));//clForeground //clBtnFace  //clWindow //ColorToBGRA(rgb(255,255,255))
  bmp2 := TBGRABitmap.Create(Round(PaintBox2.Width/(Grid_.X+1))+1,PaintBox2.Height, ColorToBGRA($00CCCCCC));//ColorToBGRA($00CCCCCC)//clForeground //clBtnFace  //clWindow //ColorToBGRA(rgb(255,255,255))
  ReplaceBMP:= TBGRABitmap.Create(PaintBox4.Width,PaintBox4.Height, ColorToBGRA($00000000));
  ZoomReplaceBMP:= TBGRABitmap.Create(PaintBox5.Width,PaintBox5.Height, ColorToBGRA($00000000));

  Background_.Canvas2D.lineWidth:=1;
  Background_.Canvas2D.strokeStyle ('rgb(55,255,55)');
  Background_.Canvas2D.stroke();

  Background_.JoinStyle := pjsBevel;
  Background_.PenStyle := psSolid;

  c := ColorToBGRA(rgb(250,50,50));

  for i := 0 to 500 do
  begin
    Po1[i]:=0;
  end;

  i2:=Round(PaintBox2.Width/(Grid_.X+1));
  i3:=0;
  Po2:=0;
  for i := 0 to (Grid_.X) do
  begin
    i3:=i3+i2;
    Po2:=Po2+1;
    Po1[i]:=i3;
    Background_.DrawPolyLineAntialias([PointF(i3,0), PointF(i3,PaintBox2.Height)],c,1);
  end;

  i2:=Round(PaintBox2.Height/(Grid_.Y+1));
  i3:=0;
  for i := 0 to (Grid_.Y) do
  begin
    i3:=i3+i2;
    Background_.DrawPolyLineAntialias([PointF(0,i3), PointF(PaintBox2.Width,i3)],c,1);
  end;

  //bmp2.PutImage(5,2,Background_,dmDrawWithTransparency);
  //bmp2:=Background_.Resample(Grid_.X*2, PaintBox2.Height) as TBGRABitmap; //stretch
  //Trect_.TopLeft.x:=5;
  //Trect_.TopLeft.y:=2;
  //Trect_.BottomRight.x:=15;//Grid_.X*21;
  //Trect_.BottomRight.y:=PaintBox2.Height;
  //Background_.Draw(bmp2.Canvas,IT,True); //stretch
  //bmp2.Canvas2D.drawImage(bmp,5,2,15,PaintBox2.Height); //stretch

  //bmp.PutImage(0,0,Background_,dmDrawWithTransparency);

  Trect_.TopLeft.x:=0;
  Trect_.TopLeft.y:=0;
  Trect_.BottomRight.x:=bmp2.Width;
  Trect_.BottomRight.y:=bmp2.Height;
  bmp2.PutImagePart(0,0,Background_,Trect_,dmDrawWithTransparency);
  Positioning:=(PaintBox2.Width mod (Trect_.BottomRight.x-1));
  //bmp2.DrawPolyLineAntialias([PointF(0,0), PointF(0,bmp2.Height)],c,1);

end;

procedure TForm1.Button1Click(Sender: TObject);
begin
  Label1.Visible:=True;
  Label2.Visible:=True;
  Label3.Visible:=True;
  MainLoop();
end;

procedure TForm1.Button2Click(Sender: TObject);
begin
  Speed_frame:=0.02;
end;

procedure TForm1.Button3Click(Sender: TObject);
begin
  Speed_frame:=0.029;
end;

procedure TForm1.Button4Click(Sender: TObject);
begin
  Run_:=False;
  bmp.Draw(PaintBox2.Canvas,0,0,True);
  bmp2.Draw(PaintBox3.Canvas,0,0,True);

  Label1.Visible:=False;
  Label2.Visible:=False;
  Label3.Visible:=False;
end;

procedure TForm1.Button5Click(Sender: TObject);
begin
  Speed_frame:=0.1;
end;

procedure TForm1.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  Run_:=False;

end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  timer_.Free;
  Background_.Free;
  bmp.Free;
  bmp2.Free;

 // ReplaceBMP.FreeReference;
 // ReplaceBMP.FreeInstance;
  ReplaceBMP.Free;
  ZoomReplaceBMP.Canvas2D.Destroy;

end;

procedure TForm1.PaintBox2MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  Mouse_.Current_Timer1:=0;
  Mouse_.MouseDown:=True;
end;

procedure TForm1.PaintBox2MouseLeave(Sender: TObject);
begin
  Mouse_.MouseDown:=False;
  Mouse_.Current_Timer1:=0;
end;

procedure TForm1.PaintBox2MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  Mouse_.X:=X;
  Mouse_.Y:=Y;
end;

procedure TForm1.PaintBox2MouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  Mouse_.MouseDown:=False;
  Mouse_.Current_Timer1:=0;
end;

end.

