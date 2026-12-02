/*
ToDoList:
Перерисовать окна для адаптации с любым шрифтом.
Добавить выбор чередования байт при отправке данных шаблона DEC.
Сделать поиск в табице (буферизировать текст при нажатии "Найти", а не постоянно). (нужен ли?)
Автоматическая карта модбас:
	Для режима слейв:
		Добавить в класс Slave генератор сигнала "трапецию".
	Добавить в SyncSlaveRegs учет coil регистров.
*/

; #requires AutoHotkey v2.0.19
Version:="4.7"
setworkingdir a_scriptdir
InitDone:=false
;------------------------------------------------;
#SingleInstance off                               ;
if (A_Args.Length=3 and A_Args[3]="ASyncCOMPort") ;
{                                                 ;
	ASyncCOMPort()                                 ; Always must be the first strings of the script
	return                                        ;
}                                                 ;
Device:=ASyncCOMPort(100,,,,,,,OnRecieve)         ;
Device.Critical:=true                             ;
;------------------------------------------------;

if !FileExist("debug")
	OnError LogError
LogError(e,mode)
{
	static Errors:=[]
	new:=true
	for k,v in Errors
	{
		if (e.Line=v[1] and e.Message=v[2])
		{
			new:=false
			break
		}
	}
	if new
	{
		Errors.Push([e.Line,e.Message])
		eText:=FormatTime() "`t" mode "`n"
		eText.="Error on line " e.Line ": " e.Message "`n"
		eText.="What: " e.What "`tWhy: " e.Extra "`n"
		eText.=	e.Stack "`n"
		FileAppend(eText,A_ScriptName "_errorlog.txt")
	}
	if (mode="Return")
		return -1
}

;HotKey "^!L",LL
;LL(*)
;{
;	ListLines
;}

#include "License.txt"
#include "Class ASyncCOMPort.ahk2"
#include "Class Graph.ahk2"
#include "Class Tool_Tip.ahk2"
#include "CreateGui.ahk2"
#include "GuiFunc.ahk2"

OnExit Exit
Exit(*)
{
	exitapp
}
A_IconHidden:=1

MainToolTip:=Tool_Tip()

CreateVars()
CreateMenus()
CreateMainGui()
CreateFiltGui()
CreateAddGui()
CreateHelpGui()
CreateAboutGui()
CreateMBMGui()
CreateMBMAddGui()
CreateMBMModAddrGui()
CreateMBMModTimeOutGui()
CreateMBMChaValGui()
CreateMBMGenValGui()
CreateReturnPackGui()
OnMessage 0x0200,WM_MOUSEMOVE
OnMessage 0x0201,WM_LBUTTONDOWN
MainGraph:=Graph()
MainGraph.GuiGraph.Opt("+Owner" MainGui.Hwnd)
MainGraph.DataArray:=[]
MainGraphItem:=[0,"","-"]
AceptSettings()
Settimer MainLoop,100

Stgs:=MainGui.Submit(false)
Filtr:=FiltGui.Submit(false)
AddCSLenght:=(Stgs.AddCS>2 ? 2:Stgs.AddCS-1)
SubmitAll()
AddCSSelect()

InitDone:=true

MainLoop(*)
{
	global Attempt
	if !Device.Exist
		ExitApp
	if (!Attempt and !Device.COMOk)
	{
		Attempt:=true
		DisconnectCOM()
		_text_.Text:=COMPort "`n`t`tОтключен`nПовторите попытку подключения"
		SetMBMStatusBar()
		StBar.SetText(COMPort " отключен")
	}
;tooltip a_tickcount "`n" Stgs.RTU_SlaveAdressHEX "`n" Stgs.RTU_SlaveAdress
}

GetNextMBID()
{
	static LastMBID:=0

	CurrentMBID:=0
 	FirstMBID:=0
	GetId:=false
	if !LastMBID
		GetId:=true
	For MBID,MBMObj in MBMap
	{
 		if (!FirstMBID and MBMap[MBID].Check)
 			FirstMBID:=MBID
		if (GetId and MBMap[MBID].Check)
		{
			CurrentMBID:=MBID
			Break
		}
		if (MBID=LastMBID)
			GetId:=true
	}
 	if (CurrentMBID=0)
 		CurrentMBID:=FirstMBID
	LastMBID:=CurrentMBID
	Return CurrentMBID
}

MBMUpdate()
{
	global MBMListUpdate
	MBMListUpdate:=true
	SaveSelect:=_MBMList_.GetNext()
	_MBMList_.Opt("-Redraw")
	_MBMList_.Delete()
	PrevAddress:=0
	For MBID,MBMObj in MBMap
	{
		Address:=MBID>>56 & 0xFF
		Command:=MBID>>48 & 0xFF
		MBReg:=MBID>>32 & 0xFFFF
		MBNum:=MBID>>16 & 0xFFFF
		b:=(Command=1 or Command=2 or Command=15)? "b":""
		RegType:=RTU_Command_List[Command>6?Command-8:Command]
		if !PrevAddress
			PrevAddress:=Address
		;MBMObj.Vals:=[]
		;MBMObj.Vals[1]:={Start:0,Type:"LV_WORD_10",Val:"",Arr:[],Comment:"",ValRaw:"",GenParams:""}
		if (PrevAddress!=Address)
			_MBMList_.Add("Icon" ICON_EMPTY,,0)
		PrevAddress:=Address
		loop MBMObj.Vals.Length
		{
			Item:=MBMObj.Vals[a_index]
			if (Command=1 or Command=2 or Command=15)
			{
				MBMReg:=MBReg+(Item.Start*8)
				MBMReg.=" (" format("0x{:02x}",MBMReg) ")"
			}
			else
			{
				if (Item.Start&1)
				{
					MBMReg:=MBReg+(Item.Start//2)
					MBMReg.="lo (" format("0x{:02x}",MBMReg) ")"
				}
				else
				{
					MBMReg:=MBReg+(Item.Start//2)
					MBMReg.=" (" format("0x{:02x}",MBMReg) ")"
				}
			}
			Icon:=(a_index=1)?ICON_START:0
			_MBMList_.Add("Icon" Icon " " (MBMObj.Check=1 ? "Check":"")
						,a_index=1?Address:"" ; Адрес.
						,a_index=1?MBID:"" ; ID.
						,a_index=1?RegType:"" ; Тип регистра.
						,a_index=1?MBNum . b:"" ; Количество регистров.
						,MBMReg ; № регистра.
						,Item.Start ; Offset.
						,SubStr(Item.Type,4) ; Тип данных.
						,Item.Val ; Значение.
						,"" ; Значение HEX.
						,"" ; Значение BIN.
						,"/" ; Актуальность.
						,RegExReplace(Item.Comment,"`n"," `n")) ; Коментарий.
		}
	}
	MBMListUpdate:=false
	UpdateGraArr()
	if (SaveSelect>_MBMList_.GetCount())
	{
		SaveSelect:=_MBMList_.GetCount()
		_MBMList_.Item:=SaveSelect
	}
	_MBMList_.Modify(SaveSelect,"Focus Select")
	_MBMList_.Opt("+Redraw")

}

MBMUpdateValues()
{
	if (ParsingRun or MBMListUpdate)
		return
	if SchdlMBMRemove.Length
		MBMRemoveItem()

	global MBMNext,MBMSendID
	if MBMRun
	{
		if (MBMModeC=MBMMode_.Master and MBMNext)
		{
			MBID:=GetNextMBID()
			MBMNext:=0
			if !MBID
				MBMNext:=1
			else
			{
				MBMSendID:=MBID
				SBSendData()
				SetTimer(MBMTimeOut,-MBMTime_Out)
			}
		}
;		else if (MBMModeC=MBMMode_.Slave)
;		{
;			if (MBMSendID and MBMap.Has(MBMSendID))
;			{
;				
;			}
;		}
	}

	MBID:=0
;	_MBMList_.Opt("-Redraw")
	loop _MBMList_.GetCount()
	{
		i:=a_index
		tmp8:=_MBMList_.GetText(i,2)
		MBID:=tmp8!=""?Number(tmp8):MBID
		if (MBMap.Has(MBID) and MBMap.Has(MBID))
		{
			Start:=Number(_MBMList_.GetText(i,6))
			Type:="LV_" _MBMList_.GetText(i,7)
			Act:=Actual(MBMap[MBID].Act)
			sch:=0
			loop MBMap[MBID].Vals.Length
			{
				if (MBMap[MBID].Vals[a_index].Start=Start and MBMap[MBID].Vals[a_index].Type=Type)
				{
					sch:=a_index
					break
				}
			}
			if sch
			{
				Val:=MBMap[MBID].Vals[sch].Val
				HEX:=""
				BIN:=""
				ValRaw:=MBMap[MBID].Vals[sch].ValRaw
				if IsNumber(ValRaw)
				{
					buf:=DECToDATA(Number(ValRaw),false,Slave.typemapRaw.%Type%,typesize.%Type%)
					tmp:=Buffer(8,0)
					loop Parse typeorder.%Type%
						NumPut("UChar",NumGet(buf,A_Index-1,"UChar"),tmp,A_LoopField)
					HEX:=DATAtoHEX(tmp,0,typesize.%Type%)
					BIN:=DATAtoBIN(tmp,0,typesize.%Type%)
				}
				_MBMList_.Modify(i, ,,,,,,,,Val,HEX,BIN,Act)
;	LVColumns:=["N","№_byte","Description",
;							"BIN","SYM","HEX","DEC",
;							"WORD_10","WORD_01","INT_10","INT_01",
;							"DWORD_3210","DWORD_1032","DWORD_2301","DWORD_0123",
;							"DINT_3210","DINT_1032","DINT_2301","DINT_0123",
;							"Float_3210","Float_1032","Float_2301","Float_0123"]
			}
		}
	}
;	_MBMList_.Opt("+Redraw")
}
Actual(Act)
{
	if (Act=-1)
		return "CRC"
	else if (Act=-2)
		return "TimeOut"
	v:=Mod(Act,3)
	if (v=0)
		return "|"
	else if (v=1)
		return "—"
	else if (v=2)
		return "•"
}

MBMRemoveItem()
{
	Critical
	global SchdlMBMRemove,RemovingMBM
	Removed:=false
	DeletedAddress:=0
	For Item in SchdlMBMRemove
	{
		if (!MBMap.Has(Item[1]) and Item[1]!=-1)
			Continue
		Removed:=true
		if (Item[2]=-1) ; удалить 1 запрос целиком
		{
			MBMDelete(Item[1])
			Continue
		}
		if (Item[2]=-2) ; удалить всю карту
		{
			Items:=[]
			For MBID in MBMap
				Items.Push(MBID) ; Если удалять здесь, то не все элементы попадают в перечисление
			For MBID in Items
				MBMDelete(MBID) ; Поэтому удаляю через отдельный цыкл
			Continue
		}
		if (Item[2]=-3) ; удалить все элементы без значений
		{
			Items:=[]
			For MBID,MBMObj in MBMap
			{
				loop MBMObj.Vals.Length
				{
					if (MBMObj.Vals[a_index].Val="")
						Items.InsertAt(1,[MBID,a_index])
				}
			}
			For v in Items
			{
				MBMap[v[1]].Vals[v[2]].Arr:=""
				MBMap[v[1]].Vals.RemoveAt(v[2],1)
				if !MBMap[v[1]].Vals.Length
					MBMDelete(v[1])
			}
			Continue
		}
		if (Item[3]=-2) ; удалить все элементы кроме выбранного
		{
			loop (MBMap[Item[1]].Vals.Length-Item[2])
			{
				MBMap[Item[1]].Vals[Item[2]+1].Arr:=""
				MBMap[Item[1]].Vals.RemoveAt(Item[2]+1,1)
			}
			loop (Item[2]-1)
			{
				MBMap[Item[1]].Vals[1].Arr:=""
				MBMap[Item[1]].Vals.RemoveAt(1,1)
			}
			Continue
		}
		if MBMap[Item[1]].Vals.Has(Item[2])
		{
			MBMap[Item[1]].Vals[Item[2]].Arr:=""
			MBMap[Item[1]].Vals.RemoveAt(Item[2],1)
			if !MBMap[Item[1]].Vals.Length
				MBMDelete(Item[1])
			Continue
		}
	}
	if Removed
	{
		MBMUpdate()
		SchdlMBMRemove:=[]
	}
	RemovingMBM:=false
}
MBMDelete(MBID)
{
	DeletedAddress:=MBID>>56 & 0xFF
	MBMap.Delete(MBID)
	GrafDelet:=true
	For MBID,MBMObj in MBMap
	{
		Address:=MBID>>56 & 0xFF
		if (Address=DeletedAddress)
		{
			GrafDelet:=false
			break
		}
	}
	if (GrafDelet and Grafs.Has(DeletedAddress))
	{
		Grafs[DeletedAddress].Delete:=true
		Grafs.Delete(DeletedAddress)
	}
}

OnRecieve(Port,Reset:=0)
{
	if (!InitDone or IsContextMenu())
		return
	global ParsingRun,StopProc
	ParsingRun:=true
	global Stgs,Filtr,_Float,FloatFormat,LV_Redraw,InWork,FirstFound,MBMap
	static tmpbuf:=Buffer(8)
	static _Glued:=false
	static _Splited:=false
	static _CRCOk:=false
	static ExtraParse:=false
	static PrevStamp:=[0,0,0]
	static NewRegs:=false

	static ParseItem:=0
	static ResetNum:=0

	Num:=Port.Package.Length

	if (Reset=-9999999999) ; вернуть все
	{
		ParseItem:=0
		MainGraph.DataArray:=[]
	}
	else if (Reset>0) ; вернуть с начала
	{
		if (Reset>Num)
			Reset:=Num
		ResetNum:=Reset
		ParseItem:=0
		MainGraph.DataArray:=[]
	}
	else if (Reset<0) ; вернуть с конца
	{
		if (-Reset>Num)
			Reset:=-Num
		ParseItem:=Num+Reset
		MainGraph.DataArray:=[]
	}

	Count:=Num-ParseItem
	if (Count<0)
	{
		ParseItem:=Num
		Count:=0
	}

	static TimeStPrev:="",TimeMsPrev:="",_PrevCRCok:=false
	static tmp0:="",tmp1:="",tmp2:="",_PrevMessage_Type:=""
	static PrevRegNum:=0,PrevByteCot:=0
	static SWColorOnce:=false

	if LV_Redraw
	{
		LV_Redraw:=false
		_InText_.Opt("-Redraw")
		_List_.Opt("-Redraw")
	}
	if (_List_.GetCount()>Rownums)
		Update()
	Progress.Value:=_List_.GetCount()/Rownums*100
	loop Count
	{
		ParseItem++
		if (ResetNum and ParseItem>ResetNum)
		{
			ResetNum:=0
			ParseItem:=Port.Package.Length
		}
		if (ParseItem>Port.Package.Length)
			break
		_Glued:=false
		_Splited:=false
		SplitedCount:=0
		NextSplitedC:=0
		_CRCOk:=false
		ReParse:
		InWork:=Num-ParseItem
		E_Bufinfo.Text:="В обработке " InWork
		if (!SWColorOnce and InWork>10)
		{
			SWColorOnce:=true
			E_Bufinfo.Opt("cRed")
		}
		else if (SWColorOnce and InWork<=10)
		{
			SWColorOnce:=false
			E_Bufinfo.Opt("cBlack")
		}
		Data:=Port.Package[ParseItem]
		size:=Port.Package[ParseItem].Length
		Stamp:=Port.TimeStamp[ParseItem]
		if (size>Stgs.MaxPackageLength)
			size:=Stgs.MaxPackageLength

; анализ пакетов.
		MBID:=ByteCot:=RegNum:=RegCot:=0
		GrID:=""
		_Addres:=Data[1]
		if (size>1)
			_Command:=Data[2]
		if (size>2)
			_Byte:=Data[3]
		if (ParseItem=1)
			TimeStPrev:=TimeMsPrev:=""
		static PrevMBID:=0
		_Message_Type:=""
		if (Stgs.ADDCS!=1)
		{
			if (size>4)
				RegNum:=Data[3]<<8 | Data[4]
			if (size>6)
			{
				RegCot:=Data[5]<<8 | Data[6]
				ByteCot:=RegCot*2
				if (_Command=1 or _Command=2 or _Command=15)
					ByteCot:=ceil(RegCot/8)
				if (_Command=5 or _Command=6)
					ByteCot:=2
			}
			; определить корректность контрольной суммы
			if !_CRCOk
			{
				if (size>2 and Stgs.AddCS>=4)
				{
					tmp1:=(Data[size]<<8)|Data[size-1]
					tmp2:=CRC_RTU(Data,size-2)
					_CRCOk:=(tmp1=tmp2)
				}
				else if (size>2 and (Stgs.AddCS=2 or Stgs.AddCS=3))
				{
					tmp0:=CRC16(Data,size-AddCSLenght,(Stgs.ChoiceCSType=1),Stgs.Polynom,Stgs.InitVal,Stgs.Revin,Stgs.RevOut,Stgs.XorOut,Stgs.RevPoly)
					if (Stgs.AddCS=2)
						tmp1:=Data[size]
					else if (Stgs.AddCS=3)
						tmp1:=(Data[size]<<8)|Data[size-1]
					tmp2:=(Stgs.AddCS=3) ? tmp0 : tmp0&0xff
					_CRCOk:=(tmp1=tmp2)
				}
			}
			if (!_CRCOk and ParseItem>1 and !_PrevCRCok)
			{
				; склеивание пакетов
				_Glued:=false
				GluedB:=Port.Package[ParseItem-1].Clone()
				GlSize:=GluedB.Length
				if (GlSize>Stgs.MaxPackageLength)
					GlSize:=Stgs.MaxPackageLength
				loop size
					GluedB.Push(Data[a_index])
				if (Stgs.AddCS>=4 and GlSize>2)
				{
					tmp1:=(GluedB[GlSize]<<8)|GluedB[GlSize-1]
					tmp2:=CRC_RTU(GluedB,GlSize-2)
					if (tmp1 and tmp2)
						_CRCOk:=(tmp1=tmp2)
				}
				else if (GlSize>2 and (Stgs.AddCS=2 or Stgs.AddCS=3))
				{
					tmp0:=CRC16(GluedB,GlSize-AddCSLenght,(Stgs.ChoiceCSType=1),Stgs.Polynom,Stgs.InitVal,Stgs.Revin,Stgs.RevOut,Stgs.XorOut,Stgs.RevPoly)
					if (Stgs.AddCS=2)
						tmp1:=GluedB[GlSize]
					else if (Stgs.AddCS=3)
						tmp1:=(GluedB[GlSize]<<8)|GluedB[GlSize-1]
					tmp2:=(Stgs.AddCS=3) ? tmp0 : tmp0&0xff
					_CRCOk:=(tmp1=tmp2)
				}
				if _CRCOk
				{
					if (_List_.GetCount()>=(GlSize+1))
					loop (GlSize+1)
					{
						if LV_Redraw
						{
							LV_Redraw:=false
							_List_.Opt("-Redraw")
						}
						_List_.Delete(_List_.GetCount())
					}
					Port.Package.Pop()
					ParseItem--
					Port.Package[ParseItem]:=GluedB.Clone()
					Data:=Port.Package[ParseItem]
					size:=Port.Package[ParseItem].Length
					if (size>Stgs.MaxPackageLength)
						size:=Stgs.MaxPackageLength
					Stamp:=Port.TimeStamp[ParseItem]
					_Glued:=true
					_Addres:=Data[1]
					if (size>1)
						_Command:=Data[2]
					if (size>2)
						_Byte:=Data[3]
					if (size>4)
						RegNum:=Data[3]<<8 | Data[4]
					if (size>6)
					{
						RegCot:=Data[5]<<8 | Data[6]
						ByteCot:=RegCot*2
						if (_Command=1 or _Command=2 or _Command=15)
							ByteCot:=ceil(RegCot/8)
						if (_Command=5 or _Command=6)
							ByteCot:=2
					}
				}
			}
			if (!_CRCOk and size>4 and !_Glued)
			{
				; разделение пакета
				_Splited:=false
				loop size-4
				{
					BN:=a_index+4
					if (Stgs.AddCS>=4)
					{
						tmp1:=(Data[BN]<<8)|Data[BN-1]
						tmp2:=CRC_RTU(Data,BN-2)
						if (tmp1 and tmp2)
							_CRCOk:=(tmp1=tmp2)
					}
					else if (Stgs.AddCS=2 or Stgs.AddCS=3)
					{
						tmp0:=CRC16(Data,BN-AddCSLenght,(Stgs.ChoiceCSType=1),Stgs.Polynom,Stgs.InitVal,Stgs.Revin,Stgs.RevOut,Stgs.XorOut,Stgs.RevPoly)
						if (Stgs.AddCS=2)
							tmp1:=Data[BN]
						else if (Stgs.AddCS=3)
							tmp1:=(Data[BN]<<8)|Data[BN-1]
						tmp2:=(Stgs.AddCS=3) ? tmp0 : tmp0&0xff
						_CRCOk:=(tmp1=tmp2)
					}
					if _CRCOk
					{
						SplitData1:=[]
						loop BN
							SplitData1.Push(Data[a_index])
						SplitData2:=[]
						loop (size-BN)
							SplitData2.Push(Data[BN+a_index])
						Port.Package[ParseItem]:=SplitData1.Clone()
						Port.Package.InsertAt(ParseItem+1,SplitData2.Clone())
						Port.TimeStamp.InsertAt(ParseItem+1,Port.TimeStamp[ParseItem].Clone())
						Data:=Port.Package[ParseItem]
						size:=Data.Length
						if (size>Stgs.MaxPackageLength)
							size:=Stgs.MaxPackageLength
						_Splited:=true
						ExtraParse:=true
						SplitedCount++
						GoTo ReParse
					}
				}
				if !_Splited
				{
					; посмотреть с другой стороны
					loop size-4
					{
						SZ:=a_index+3
						BN:=size-SZ
						SplitData2:=[]
						loop SZ
							SplitData2.Push(Data[BN+a_index])
						if (Stgs.AddCS>=4)
						{
							tmp1:=(SplitData2[SZ]<<8)|SplitData2[SZ-1]
							tmp2:=CRC_RTU(SplitData2,SZ-2)
							if (tmp1 and tmp2)
								_CRCOk:=(tmp1=tmp2)
						}
						else if (Stgs.AddCS=2 or Stgs.AddCS=3)
						{
							tmp0:=CRC16(SplitData2,SZ-AddCSLenght,(Stgs.ChoiceCSType=1),Stgs.Polynom,Stgs.InitVal,Stgs.Revin,Stgs.RevOut,Stgs.XorOut,Stgs.RevPoly)
							if (Stgs.AddCS=2)
								tmp1:=SplitData2[SZ]
							else if (Stgs.AddCS=3)
								tmp1:=(SplitData2[SZ]<<8)|SplitData2[SZ-1]
							tmp2:=(Stgs.AddCS=3) ? tmp0 : tmp0&0xff
							_CRCOk:=(tmp1=tmp2)
						}
						if _CRCOk
						{
							_CRCOk:=false
							SplitData1:=[]
							loop BN
								SplitData1.Push(Data[a_index])
							Port.Package[ParseItem]:=SplitData1.Clone()
							Port.Package.InsertAt(ParseItem+1,SplitData2.Clone())
							Port.TimeStamp.InsertAt(ParseItem+1,Port.TimeStamp[ParseItem].Clone())
							Data:=Port.Package[ParseItem]
							size:=Data.Length
							if (size>Stgs.MaxPackageLength)
								size:=Stgs.MaxPackageLength
							_Splited:=true
							ExtraParse:=true
							SplitedCount++
							NextSplitedC++
							GoTo ReParse
						}
					}
				}
			}
			_PrevCRCok:=_CRCOk
			; определить тип пакета Modbus
			if (Stgs.AddCS>=4 and size>2)
			{
				if _CRCOk
				{
					if (_Command>=1 and _Command<=4)
					{
						tmp1:=Data[3]
						if (size=tmp1+5)
						{
							_Message_Type:="Ответ"
							if (tmp1=3 and _Command=3)
								_Message_Type:="Запрос"
						}
						else if (size=8)
							_Message_Type:="Запрос"
					}
					else if (_Command=5 or _Command=6)
						_Message_Type:="Запрос/Ответ"
					else if (size>6 and (_Command=0x0f or _Command=0x10))
					{
						if (size=Data[7]+9)
							_Message_Type:="Запрос"
						else
							_Message_Type:="Ответ"
					}
					if (_Message_Type="Запрос" or _Message_Type="Запрос/Ответ")
					{
						MBReg:=(size>4) ? Data[3]<<8|Data[4] : 0
						MBNum:=(size>6 and _Command!=5 and _Command!=6) ? Data[5]<<8|Data[6] : 1
						MBID:=_Addres<<56 | _Command<<48 | MBReg<<32 | MBNum<<16 | ByteCot
					}
				}
			}
		}
		if (_CRCOk and !FirstFound and !Stamp[3])
			FirstFound:=_Addres
		if (MBID and !MBMap.Has(MBID) and MBMModeC!=MBMMode_.Master)
		{
			MBMap[MBID]:={}
			MBMap[MBID].Vals:=[] ; Список элементов из регистра
			MBMap[MBID].Val:=unset ; 
			MBMap[MBID].Act:=0 ; Актуальность данных
			MBMap[MBID].Check:=MBMAutoV ; Работа с регистром активна
			MBReg:=MBID>>32 & 0xFFFF

			AddMBMSlave(MBID)

			if (_Command=1 or _Command=2 or _Command=15)
			{
				loop ceil(RegCot/8)
					MBMap[MBID].Vals.Push({Start:a_index-1,Type:"LV_DEC",Val:"",Arr:[[0,A_Now,A_MSec],[0,A_Now,A_MSec]],Comment:"Регистр " MBReg " с байта " a_index-1,ValRaw:"",GenParams:""})
			}
			else if (_Command=5 or _Command=6)
				MBMap[MBID].Vals.Push({Start:0,Type:"LV_WORD_10",Val:"",Arr:[[0,A_Now,A_MSec],[0,A_Now,A_MSec]],Comment:"Регистр " MBReg,ValRaw:"",GenParams:""})
			else
			{
				loop RegCot
					MBMap[MBID].Vals.Push({Start:(a_index-1)*2,Type:"LV_WORD_10",Val:"",Arr:[[0,A_Now,A_MSec],[0,A_Now,A_MSec]],Comment:"Регистр " MBReg " с байта " (a_index-1)*2,ValRaw:"",GenParams:""})
			}
			NewRegs:=true
		}

		; отфильтровать пакеты.
		Filtered:=false
		if (Stamp[3] and !Stgs.ShowSended) ; отправленный пакет не отрисовывать.
			Filtered:=true
		else if (Filtr._Message_EN=2 and _Message_Type="Запрос")
			Filtered:=true
		else if (Filtr._Message_EN=3 and _Message_Type="Ответ")
			Filtered:=true
		else if (Stgs.AddCS>1 and Filtr._CRC_EN and !_CRCOk)
			Filtered:=true
		else if (Stgs.AddCS>1 and Filtr._CRC_DIS and _CRCOk)
			Filtered:=true
		else if (Filtr._Addres_EN and _Addres!=Filtr._AddresDEC)
			Filtered:=true
		else if (Filtr._Command_EN and _Command!=Filtr._CommandDEC)
			Filtered:=true
		else if (Filtr._Byte_EN and _Byte!=Filtr._ByteDEC)
			Filtered:=true

; отрисовка пакетов.
		LV_N:=LV_Description:=LV_DEC:=""
		LV_BIN:=LV_SYM:=LV_HEX:=""
		LV_WORD_10:=LV_WORD_01:=""
		LV_INT_10:=LV_INT_01:=""
		LV_DINT_3210:=LV_DINT_1032:=LV_DINT_2301:=LV_DINT_0123:=""
		LV_DWORD_3210:=LV_DWORD_1032:=LV_DWORD_2301:=LV_DWORD_0123:=""
		LV_Float_3210:=LV_Float_1032:=LV_Float_2301:=LV_Float_0123:=""
		LV_tmp:=""
		tmp_intext:=""

		regcount:=0
		Mapcount:=0
		RTUErrorWasOcured:=false
		StrtReg:=0

		if PrevStamp[1]
		{
			tmp1:=MainGraph.TimeSub(Stamp,PrevStamp)
			_List_.Add("Icon" ICON_EMPTY,"`t" tmp1 " ms")
		}
		PrevStamp:=Stamp

		ParseData:
		loop size ; парсим пакет.
		{
			i:=a_index
			Request:=false
			if (i=1)
				LV_N:=ParseItem
			else
				LV_N:=""
			LV_Description:=i-1
			if (i=1)
				LV_Description:=0 "-" size-1 " Bytes"
			LV_DEC:=Data[i]
			LV_BIN:=INTtoBIN(LV_DEC) ;format("0x{:02b}",LV_DEC)
			NumPut("UChar",Data[i],tmpbuf)
			LV_SYM:=StrGet(tmpbuf,1,"CP" CodePage) ;Chr(LV_DEC)
			LV_HEX:=format("0x{:02x}",LV_DEC)
			LV_WORD_10:="" ; WORD 10
			LV_WORD_01:="" ; WORD 01
			LV_INT_10:="" ; INT 10
			LV_INT_01:="" ; INT 01
			LV_DWORD_3210:="" ; DWORD 3210
			LV_DWORD_1032:="" ; DWORD 1032
			LV_DWORD_2301:="" ; DWORD 2301
			LV_DWORD_0123:="" ; DWORD 0123
			LV_DINT_3210:="" ; DINT 3210
			LV_DINT_1032:="" ; DINT 1032
			LV_DINT_2301:="" ; DINT 2301
			LV_DINT_0123:="" ; DINT 0123
			LV_Float_3210:="" ; Float 3210
			LV_Float_1032:="" ; Float 1032
			LV_Float_2301:="" ; Float 2301
			LV_Float_0123:="" ; Float 0123
			LV_Icon:=ICON_EMPTY

			if (size-i+2>2 and size>1)
			{
				numput("UShort",Data[i]<<8|Data[i+1],tmpbuf,0)
				LV_WORD_10:=numget(tmpbuf,0,"UShort")
				LV_INT_10:=numget(tmpbuf,0,"Short")
				numput("UShort",Data[i+1]<<8|Data[i],tmpbuf,0)
				LV_WORD_01:=numget(tmpbuf,0,"UShort")
				LV_INT_01:=numget(tmpbuf,0,"Short")
				AddSign(&LV_INT_10)
				AddSign(&LV_INT_01)
			}
			if (size-i+2>4 and size>3)
			{
				numput("UInt",Data[i+3]|Data[i+2]<<8|Data[i+1]<<16|Data[i]<<24,tmpbuf,0)
				LV_Float_3210:=numget(tmpbuf,0,"float")
				LV_DWORD_3210:=numget(tmpbuf,0,"uint")
				LV_DINT_3210:=numget(tmpbuf,0,"int")
				numput("UInt",Data[i+1]|Data[i]<<8|Data[i+3]<<16|Data[i+2]<<24,tmpbuf,0)
				LV_Float_1032:=numget(tmpbuf,0,"float")
				LV_DWORD_1032:=numget(tmpbuf,0,"uint")
				LV_DINT_1032:=numget(tmpbuf,0,"int")
				numput("UInt",Data[i+2]|Data[i+3]<<8|Data[i]<<16|Data[i+1]<<24,tmpbuf,0)
				LV_Float_2301:=numget(tmpbuf,0,"float")
				LV_DWORD_2301:=numget(tmpbuf,0,"uint")
				LV_DINT_2301:=numget(tmpbuf,0,"int")
				numput("UInt",Data[i]|Data[i+1]<<8|Data[i+2]<<16|Data[i+3]<<24,tmpbuf,0)
				LV_Float_0123:=numget(tmpbuf,0,"float")
				LV_DWORD_0123:=numget(tmpbuf,0,"uint")
				LV_DINT_0123:=numget(tmpbuf,0,"int")
				if Filtr._Float
				{
					if (abs(LV_Float_3210)>Filtr.FloatFilter)
						LV_Float_3210:=""
					if (abs(LV_Float_1032)>Filtr.FloatFilter)
						LV_Float_1032:=""
					if (abs(LV_Float_2301)>Filtr.FloatFilter)
						LV_Float_2301:=""
					if (abs(LV_Float_0123)>Filtr.FloatFilter)
						LV_Float_0123:=""
				}
				AddSign(&LV_DINT_3210)
				AddSign(&LV_DINT_1032)
				AddSign(&LV_DINT_2301)
				AddSign(&LV_DINT_0123)
				if !AddSign(&LV_Float_3210) and isNumber(LV_Float_3210)
					LV_Float_3210:=Format("{:+0." FloatFormat "f}",LV_Float_3210)
				if !AddSign(&LV_Float_1032) and isNumber(LV_Float_1032)
					LV_Float_1032:=Format("{:+0." FloatFormat "f}",LV_Float_1032)
				if !AddSign(&LV_Float_2301) and isNumber(LV_Float_2301)
					LV_Float_2301:=Format("{:+0." FloatFormat "f}",LV_Float_2301)
				if !AddSign(&LV_Float_0123) and isNumber(LV_Float_0123)
					LV_Float_0123:=Format("{:+0." FloatFormat "f}",LV_Float_0123)
			}

			if (i=1)
			{
				LV_Icon:=ICON_START
				if !_Message_Type
					LV_N:="Start " ParseItem . (_Glued?"				склееный пакет":(_Splited?"				разделенный пакет":""))
				else
					LV_N:=_Message_Type " " ParseItem . (_Glued?"				склееный пакет":(_Splited?"				разделенный пакет":""))
			}

			if (Stgs.AddCS>=4)
			{
	; работаем с Modbus
				if _CRCOk
				{
					LV_Description:=""
					if (_Message_Type="Ответ") ; ---------------------------------------------------------
					{
						if (_Command>=1 and _Command<=4)
						{
							if (i=3)
							{
								if !RTUErrorWasOcured
									LV_Description:="Кол-во байт далее"
								else
									LV_Description:=RTUErr[LV_DEC]
								LV_Icon:=ICON_INFO
							}
							if (i>3 and i<size-1)
							{
								if (_Command=1 or _Command=2)
								{
									LV_Icon:=ICON_REGISTER
									if (_PrevMessage_Type="Запрос")
									{
										reg_count:=regcount+PrevRegNum
										LV_N:="Значения битов в регистрах"
										LV_Description:=(regcount+1)*8 "-" regcount*8
									}
									else
									{
										LV_N:="Значения битов по смещению"
										LV_Description:=(regcount+1)*8 "-" regcount*8
									}
									regcount++
								}
								if ((_Command=3 or _Command=4) and !(i&1))
								{
									LV_Icon:=ICON_REGISTER
									if (_PrevMessage_Type="Запрос")
									{
										reg_count:=regcount+PrevRegNum
										LV_N:="№ регистра"
										LV_Description:=reg_count " (0x" format("{:x}",reg_count) ")"
									}
									else
									{
										LV_N:="Значения регистров по смещению"
										LV_Description:="+" regcount " (+0x" format("{:x}",regcount) ")"
									}
									regcount++
								}
								if (MBMap.Has(PrevMBID) and !RemovingMBM)
								{
									GetTime:=false
									if (i=4)
										MBMap[PrevMBID].Act++
									loop MBMap[PrevMBID].Vals.Length
									{
										if (Mapcount=MBMap[PrevMBID].Vals[a_index].Start)
										{
											mtype:=MBMap[PrevMBID].Vals[a_index].Type
											if (typesize.%mtype%=2)
												ValRaw:=LV_WORD_10 ;%("LV_WORD_" typeorder.%mtype%)%
											else if (typesize.%mtype%=4)
												ValRaw:=LV_DWORD_3210 ;%("LV_DWORD_" typeorder.%mtype%)%
											else
												ValRaw:=LV_DEC
											MBMap[PrevMBID].Vals[a_index].ValRaw:=ValRaw
											MBMap[PrevMBID].Vals[a_index].Val:=%mtype%
											MBMap[PrevMBID].Vals[a_index].Arr.Push([MBMap[PrevMBID].Vals[a_index].Val,Stamp[1],Stamp[2]])
;											MBMap[PrevMBID].Vals[a_index].Arr.Push([MBMap[PrevMBID].Vals[a_index].Val,Stamp[1],Stamp[2]])
										}
									}
								}
								Mapcount++
							}
						}
						else if (_Command=0xf or _Command=0x10)
						{
							if (i=3)
							{
								LV_Description:="Стартовый регистр"
								LV_Icon:=ICON_INFO
								LV_tmp:=LV_WORD_10
							}
							if (i=4)
								LV_Description:=LV_tmp " (" format("0x{:x}",LV_tmp) ")"
							if (i=5)
							{
								LV_Description:="Кол-во записываемых регистров"
								LV_Icon:=ICON_INFO
								LV_tmp:=LV_WORD_10
							}
							if (i=6)
								LV_Description:=LV_tmp " (" format("0x{:x}",LV_tmp) ")"
						}
					}
					else if (_Message_Type="Запрос") ; ---------------------------------------------------------
					{
						if (_Command>0 and _Command<5)
						{
							if (i=3)
							{
								LV_Description:="Стартовый регистр"
								LV_Icon:=ICON_INFO
								LV_tmp:=LV_WORD_10
							}
							if (i=4)
								LV_Description:=LV_tmp " (" format("0x{:x}",LV_tmp) ")"
							if (i=5)
							{
								if (_Command<3)
									LV_Description:="Кол-во запрашиваемых бит"
								if	(_Command>2)
									LV_Description:="Кол-во запрашиваемых регистров"
								LV_Icon:=ICON_INFO
								LV_tmp:=LV_WORD_10
							}
							if (i=6)
								LV_Description:=LV_tmp " (" format("0x{:x}",LV_tmp) ")"
						}
						else if (_Command=0xf or _Command=0x10)
						{
							if (i=3)
							{
								LV_Description:="Стартовый регистр"
								LV_Icon:=ICON_INFO
								LV_tmp:=LV_WORD_10
								StrtReg:=LV_WORD_10
							}
							if (i=4)
								LV_Description:=LV_tmp " (" format("0x{:x}",LV_tmp) ")"
							if (i=5)
							{
								LV_Description:="Кол-во записываемых регистров"
								LV_Icon:=ICON_INFO
								LV_tmp:=LV_WORD_10
							}
							if (i=6)
								LV_Description:=LV_tmp " (" format("0x{:x}",LV_tmp) ")"
							if (i=7)
							{
								LV_Description:="Кол-во байт далее = " LV_DEC
								LV_Icon:=ICON_INFO
								LV_tmp:=LV_WORD_10
							}
							if (i>7 and i<size-1)
							{
								if (_Command=0x0f)
								{
									LV_Description:=(regcount+1)*8-1 "-" regcount*8
									regcount++
									LV_Icon:=ICON_REGISTER
									LV_N:="Значения битов по смещению"
								}
								if (_Command=0x10 and !(i&1))
								{
									LV_Description:="" StrtReg+regcount " (0x" format("{:x}",StrtReg+regcount) ")"
									regcount++
									LV_Icon:=ICON_REGISTER
									LV_N:="Значение регистра №"
								}
								if (MBMap.Has(MBID) and !RemovingMBM)
								{
									GetTime:=false
									loop MBMap[MBID].Vals.Length
									{
										if (Mapcount=MBMap[MBID].Vals[a_index].Start)
										{
											mtype:=MBMap[MBID].Vals[a_index].Type
											if (typesize.%mtype%=2)
												ValRaw:=LV_WORD_10 ;%("LV_WORD_" typeorder.%mtype%)%
											else if (typesize.%mtype%=4)
												ValRaw:=LV_DWORD_3210 ;%("LV_DWORD_" typeorder.%mtype%)%
											else
												ValRaw:=LV_DEC
											MBMap[MBID].Vals[a_index].ValRaw:=ValRaw
											MBMap[MBID].Vals[a_index].Val:=%mtype%
											MBMap[MBID].Vals[a_index].Arr.Push([MBMap[MBID].Vals[a_index].Val,Stamp[1],Stamp[2]])
;											MBMap[MBID].Vals[a_index].Arr.Push([MBMap[MBID].Vals[a_index].Val,Stamp[1],Stamp[2]])
										}
									}
								}
								Mapcount++
							}
						}
					}
					else if (_Message_Type="Запрос/Ответ") ; ----------------------------
					{
						if (i=3)
						{
							LV_Description:="Регистр"
							LV_Icon:=ICON_INFO
							LV_tmp:=LV_WORD_10
						}
						if (i=4)
							LV_Description:=LV_tmp " (" format("0x{:x}",LV_tmp) ")"
						if (i=5)
						{
							LV_Description:="Значение"
							LV_Icon:=ICON_INFO
							if (LV_WORD_10=0xff00 and _Command=0x5)
								LV_tmp:="ON (" format("0x{:x}",LV_WORD_10) ")"
							else if (LV_WORD_10=0x0000 and _Command=0x5)
								LV_tmp:="OFF (" format("0x{:x}",LV_WORD_10) ")"
							else
								LV_tmp:=LV_WORD_10 " (" format("0x{:x}",LV_WORD_10) ")"
						}
						if (i=6)
							LV_Description:=LV_tmp
						if (i=5 or i=6)
						{
							if (MBMap.Has(MBID) and !RemovingMBM)
							{
								GetTime:=false
								MBMap[MBID].Act++
								loop MBMap[MBID].Vals.Length
								{
									if (Mapcount=MBMap[MBID].Vals[a_index].Start)
									{
										mtype:=MBMap[MBID].Vals[a_index].Type
										if (typesize.%mtype%=2)
											ValRaw:=LV_WORD_10 ;%("LV_WORD_" typeorder.%mtype%)%
										else if (typesize.%mtype%=4)
											ValRaw:=LV_DWORD_3210 ;%("LV_DWORD_" typeorder.%mtype%)%
										else
											ValRaw:=LV_DEC
										MBMap[MBID].Vals[a_index].ValRaw:=ValRaw
										MBMap[MBID].Vals[a_index].Val:=%mtype%
										MBMap[MBID].Vals[a_index].Arr.Push([MBMap[MBID].Vals[a_index].Val,Stamp[1],Stamp[2]])
;										MBMap[MBID].Vals[a_index].Arr.Push([MBMap[MBID].Vals[a_index].Val,Stamp[1],Stamp[2]])
									}
								}
							}
							Mapcount++
						}
					}
					if (i=1)
						LV_Description:="Адрес"
					if (i=2)
					{
						if (LV_DEC&0x80)
						{
							RTUErrorWasOcured:=true
							LV_Description:="Ошибка"
							LV_Icon:=ICON_ERROR
						}
						else
						{
							if ((LV_DEC>0 and LV_DEC<7) or LV_DEC=15 or LV_DEC=16)
							{
								LV_Description:=RTU_Command_List[LV_DEC>6?LV_DEC-8:LV_DEC]
								LV_N:=RTUF[LV_DEC]
							}
						}
					}
					if (i=3 and RTUErrorWasOcured)
					{
						LV_Description:=RTUErr.Has(LV_DEC)?RTUErr[LV_DEC]:"неизвестная"
						LV_Icon:=ICON_INFO
					}
				}
				if (i>size-2)
						LV_Description:=""
			}
			if (i>1 and Stgs.AddCS>1 and !_CRCOk)
				LV_Icon:=ICON_X
			if (Stgs.AddCS>1)
			{
				if (size>2 and ((Stgs.AddCS>2 and i=(size-1)) or (i=size)))
				{
					if _CRCOk
					{
						LV_Icon:=ICON_V
						LV_N:="CRC" ;"V"
						LV_Description:="Контрольная сумма верна"
					}
					else
					{
						LV_Icon:=ICON_CRC_ERROR
						LV_N:="CRC" ;"X"
						LV_Description:="Ошибка контрольной суммы"
					}
				}
			}
			; -------------------------------------------------------------------------------------

			tmp_intext.=(LV_DEC?LV_SYM:" ")

			if !Filtered
			{
				_List_.Add("Icon" LV_Icon
				,(Request?"|":" ") . LV_N ; N
				,i-1 ; № байта
				,LV_Description ; Description
				,LV_BIN ; BIN
				,LV_SYM ; SYM
				,LV_HEX ; HEX
				,LV_DEC ; DEC
				,LV_WORD_10 ; WORD 10
				,LV_WORD_01 ; WORD 01
				,LV_INT_10 ; INT 10
				,LV_INT_01 ; INT 01
				,LV_DWORD_3210 ; DWORD 3210
				,LV_DWORD_1032 ; DWORD 1032
				,LV_DWORD_2301 ; DWORD 2301
				,LV_DWORD_0123 ; DWORD 0123
				,LV_DINT_3210 ; DINT 3210
				,LV_DINT_1032 ; DINT 1032
				,LV_DINT_2301 ; DINT 2301
				,LV_DINT_0123 ; DINT 0123
				,LV_Float_3210 ; Float 3210
				,LV_Float_1032 ; Float 1032
				,LV_Float_2301 ; Float 2301
				,LV_Float_0123) ; Float 0123

				if (Stgs.ADDCS!=1)
				{
					if (i=1)
						GrID.=LV_DEC " "
					if (i=2)
						GrID.=LV_DEC " "
					if (i=3)
						GrID.=LV_DEC " "
					if (i=4 and Stgs.ADDCS>=4)
						GrID.=LV_Description
				}
				else if (i=1)
					GrID.=LV_Description

				if (GrID=MainGraphItem[3])
				{
					if (Stgs.ADDCS>=4 and MainGraphItem[1]>3)
					{
						if (i=MainGraphItem[1] and MainGraphItem[2])
						{
							tmp1:=%MainGraphItem[2]%
							if isNumber(tmp1)
								MainGraph.DataArray.Push([tmp1,Stamp])
;								MainGraph.DataArray.Push([tmp1,Stamp[1],Stamp[2]])
						}
					}
					else
					{
						if (i=MainGraphItem[1] and MainGraphItem[2] and (Stgs.ADDCS=1 or _CRCOk))
						{
							tmp1:=%MainGraphItem[2]%
							if isNumber(tmp1)
								MainGraph.DataArray.Push([tmp1,Stamp])
;								MainGraph.DataArray.Push([tmp1,Stamp[1],Stamp[2]])
						}
					}
				}
			}
		}
		PrevMBID:=MBID

		global MBMNext,MBMSendID
		if (MBMRun and !Stamp[3])
		{
			if (MBMModeC=MBMMode_.Master)
			{
				if (_CRCOk and _Message_Type!="Запрос")
					MBMNext:=1
				else
				{
					MBMNext:=-1
					MBMap[MBMSendID].Act:=MBMNext
				}
			}
			else if (_CRCOk and MBMModeC=MBMMode_.Slave and _Message_Type!="Ответ")
			{
				if (MBID and MBMap.Has(MBID) and MBMap[MBID].Check)
				{
					if (_Command>4)
						SyncSlaveRegs(MBID,Data)
					MBMSendID:=MBID
					SBSendData()
				}
			}
		}

		if !_List_.GetNext()
			_List_.Modify(_List_.GetCount(),"Vis")

		if !Filtered
			AppendText(tmp_intext . (Stgs.AddCRLF?"`r`n":""))

	;	t:=FormatTime(Port.TimeStamp[Num][1],"dd.MM.yyyy hh:mm:ss")
		_PrevMessage_Type:=_Message_Type
		PrevRegNum:=RegNum
		PrevByteCot:=ByteCot
		if StopProc
		{
			StopProc:=false
			ExtraParse:=false
			ParseItem:=Port.Package.Length
			Break
		}
		if (ExtraParse or NextSplitedC>1)
		{
			if !ExtraParse
				NextSplitedC--
			ExtraParse:=false
			ParseItem++
			_CRCOk:=false
			GoTo ReParse
		}
		if SplitedCount
		{
			SplitedCount++
			SCount:=Port.TimeStamp.Length
			if (SCount>SplitedCount)
			{
				FirstStamp:=Port.TimeStamp[SCount-SplitedCount]
				LastStamp:=Port.TimeStamp[SCount]
				DeltaT:=MainGraph.TimeSub(LastStamp,FirstStamp)
				AddT:=DeltaT/SplitedCount
				loop SplitedCount-1
				{
					tmpT:=MainGraph.TimeAddMs(FirstStamp,AddT*a_index)
					tmp1:=SCount-(SplitedCount-a_index)
					Port.TimeStamp[tmp1][1]:=tmpT[1]
					Port.TimeStamp[tmp1][2]:=tmpT[2]
				}
			}
		}
	}
	if !LV_Redraw
	{
		LV_Redraw:=true
		_List_.Opt("+Redraw")
		_InText_.Opt("+Redraw")
	}
	SendMessage(0xB7,,,,_InText_) ; EM_SCROLLCARET
	if NewRegs
	{
		NewRegs:=false
		SetTimer MBMUpdate,-1000
;		MBMUpdate()
	}
	ParsingRun:=false
}

AppendText(text)
{
	static E_Text_start:=Buffer(4)
	static E_Text_end:=Buffer(4)

	SendMessage(0xB0,E_Text_start.Ptr,E_Text_end.Ptr,,_InText_) ; EM_GETSEL
	length:=SendMessage(0x0E,,,,_InText_) ; WM_GETTEXTLENGTH
	SendMessage(0xB1,length,length,,_InText_) ; EM_SETSEL
	SendMessage(0xC2,true,StrPtr(text),,_InText_) ; EM_REPLACESEL
	if (NumGet(E_Text_start,"Int")!=length)
		SendMessage(0xB1,NumGet(E_Text_start,"Int"),NumGet(E_Text_end,"Int"),,_InText_) ; EM_SETSEL
}

INTtoBIN(h,size:=1)
{
;	if (h=0)
;		return "00000000"
	a:=0
	r:=""
	loop 8*size
	{
		if (a_index>1 and !a)
			r:=" " . r
		a++
		r:= (h&1) . r
		h>>>=1
		if (a=8)
			a:=0
	}
	return r
}

IsContextMenu()
{
	if (WinActive(MainGui.Hwnd) and WinExist("ahk_class #32768"))
		return true
}

AddSign(&var)
{
	if !isNumber(var)
		return
	if (var=0)
	{
		var:="0"
		return true
	}
	if (var>0)
		var:="+" var
}

CRC16(data,size,summ:=0,Polynom:=0x8005,Init:=0xFFFF,RevIn:=1,RevOut:=1,XorOut:=0,RevPoly:=0)
{
	if !RevPoly
		Polynom:=ReverseWord(Polynom)
	if !summ
	{
		z:=Init
		arr:=!(data.base=Buffer().base)
		loop size
		{
			Ind:=arr?data[a_index]:numget(data,a_index-1,"UChar")
			if !RevIn
				Ind:=ReverseBits(Ind)
			z^=Ind
			loop 8
			{
				r:=z&1
				z>>=1
				if r
					z^=Polynom
			}
		}
		if !RevOut
			z:=ReverseWord(z)
		return z^XorOut
	}
	else
	{
		sum:=0
		loop size
			sum+=data.base=Buffer().base ? numget(data,a_index-1,"uchar") : data[a_index]
		return sum
	}
}
ReverseBits(byte)
{
	tmp0:=0
	loop 8
	{
		tmp0<<=1
		tmp0|=byte&1
		byte>>=1
	}
	byte:=tmp0
	return byte
}
ReverseWord(word)
{
	return (ReverseBits(word&0xFF)<<8)|ReverseBits((word&0xFF00)>>8)
}

SwapByte(var)
{
	tmp1:=(var<<8)&0xff00
	tmp2:=(var>>8)&0x00ff
	return (tmp1|tmp2)
}

CRC_RTU(data,size)
{
	if (size<0 or size>2000)
		return -1
	hi:=0xFF
	lo:=0xFF
	arr:=!(data.base=Buffer().base)
	loop size
	{
		t:=arr?data[a_index]:numget(data,a_index-1,"UChar")
		b:=lo^t
		lo:=hi
		hi:=b
		if (hi&0x01)
			hi^=0x02, lo^=0x40
		if (hi&0x02)
			hi^=0x04, lo^=0x80
		if (hi&0x04)
			hi^=0x09
		if (hi&0x08)
			hi^=0x12
		if (hi&0x10)
			hi^=0x24
		if (hi&0x20)
			hi^=0x48
		if (hi&0x40)
			hi^=0x90
		if (hi&0x80)
			hi^=0x20, lo^=0x01
	}
	return hi<<8|lo
}
