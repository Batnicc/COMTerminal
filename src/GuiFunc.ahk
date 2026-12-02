
ComList()
{
	static dots
	dots.=">"
	if (strlen(dots)>16)
		dots:=""
	List:=SearchCOM()
	L:=""
	loop List.Length
		L.=List[a_index].Port "`t" List[a_index].Name "`n"
	if !FileOpened
		_InText_.Value:=
	(
	"Поиск " dots
	"`n`nНайденные в системе порты:`n"
	(List.Length ? L : "Портов нет.")
	"`n`n" COMPort "`n"
	Device.ErrorText
	)
}

IsDisconnect()
{
	global DeviceDiskonnect
	if DeviceDiskonnect
	{
		settimer AceptSettings,0
		settimer ComList,0
		settimer ConnectFix,0
		DeviceDiskonnect:=false
		return true
	}
}

RecalcTOT(*)
{
	E_CalcIT.Text:="Расчетный = " Device.CalcTimeout(Device.Baud_List[E_Baud.Value],Device.ByteSize_List[E_ByteSize.Value]) " ms"
}
SetDefaultCOMSett(*)
{
	E_Baud.Value:=14
	E_Parity.Value:=1
	E_ByteSize.Value:=4
	E_StopBits.Value:=1
	E_ReadIT.Value:=-1
}
ConnectFix()
{
	AceptSettings()
}
AceptAddSettings(*)
{ 
	AddGui.Hide()
	AceptSettings()
}
SBAceptSettings(*)
{
	global DeviceDiskonnect,Attempt
	DeviceDiskonnect:=false
	Attempt:=true
	AceptSettings()
}
AceptSettings(*)
{
	MainToolTip.Hide()
	global COMPort, Attempt
	static CFix:=0
	static Excuses:=["`nПодождите еще немного..."
					,"`nЧто-то идет не так,`n`t сейчас исправлю..."
					,"`nВот... вот, еще чуть чуть..."
					,"`nСкоро все будет`n`t работать, обещаю..."
					,"Та~ак... это вот сюда...`nа это сюда`nдолжно заработать."
					,"`nМожет разъем пошевелить..."
					,"`nНу я не знаю...`nПопробуй разъем перевставить."
					,"`nЯ здаюсь.`n Перезапусти программу."]
	DisconnectCOM()
	_text_.Text:="Пожалуйста, подождите..."
	SetMBMStatusBar()

	while Device.COMOk
	{
		sleep 10
		if IsDisconnect()
			return
		if (a_index>200)
		{
			Device.Diskonnect:=false
			settimer AceptSettings,0
			settimer ComList,0
			settimer ConnectFix,-3000
			CFix++
			if (CFix>Excuses.Length)
				CFix:=1
			_text_.Text:=Excuses[CFix]
			SetMBMStatusBar()
			return
		}
;tooltip "DOK " a_tickcount
	}
	Device.Diskonnect:=false
	SaveText:=_InText_.Value
	settimer ComList,1000
	if !Device.COMOk
	{
;tooltip "do"
		dots:=""
		COMPort:=""
		tmr:=0
		while !COMPort
		{
			sleep 10
;tooltip "do" a_tickcount
			if IsDisconnect()
				return
			tmr++
			if (tmr>100)
			{
				tmr:=0
				if E_COMUSB.Value
					COMPort:=SearchCOM("USB")
				else if (E_COMNom.Value and E_COMNum.Value)
					COMPort:="COM" E_COMNum.Value
				dots.=">"
				if (strlen(dots)>16)
					dots:=""
				if (!COMPort and !FileOpened)
				{
					_text_.Text:="`nCOM-порт не обнаружен`nПоиск " dots
					SetMBMStatusBar()
					StBar.SetText("COM-порт не обнаружен. Поиск " dots)
				}
			}
;			if (COMPort==UnCOMPort)
;				COMPort:=""
			if Device.Diskonnect
			{
;tooltip "off"
				_text_.Text:=COMPort "`n`t`tОтключен`nПовторите попытку подключения"
				SetTimer DiscWarn,-5000
				SetMBMStatusBar()
				StBar.SetText(COMPort " отключен")
				settimer AceptSettings,0
				settimer ComList,0
				return
			}
		}
		_text_.Text:=COMPort "`n`tподключение"
		SetMBMStatusBar()
		StBar.SetText(COMPort " подключение")
		Device.AceptSettings(COMPort,
							Device.Baud_List[E_Baud.Value],
							Device.Parity_List[E_Parity.Value],
							Device.ByteSize_List[E_ByteSize.Value],
							E_StopBits.Value,
							E_ReadIT.Value)
		While !Device.COMOk
		{
			if IsDisconnect()
				return
			if Device.COMBusy
			{
				_text_.Text:=COMPort "`n`nзанят, выберите другой"
				SetMBMStatusBar()
				StBar.SetText(COMPort " занят занят, выберите другой")
				return
			}
			if Device.COMFail
			{
				_text_.Text:=COMPort "`n`nнедоступен, выберите другой"
				SetMBMStatusBar()
				StBar.SetText(COMPort " недоступен, выберите другой")
				if !Device.Diskonnect
					settimer AceptSettings,-3000
				else
				{
					settimer AceptSettings,0
					settimer ComList,0
				}
				return
			}
		}
		settimer ComList,0
		SetTimer DiscWarn,0
		CFix:=1
		_text_.Text:="Подключен " COMPort ".`n`n`t`tОтключиться"
		SetMBMStatusBar()
		MBMGui.Title:=COMPort " Карта регистров Modbus"
		StBar.SetText("Подключен " COMPort)
		MainGui.Title:=COMPort " Terminal v" Version
		Update()
		_InText_.Value:=SaveText
		ContinueScrol()
		Attempt:=false
	}
}

DiscWarn()
{
	MainToolTip(MainGui.Title "`nПовторите попытку подключения",,,20000,,"0xFFA0A0")
}

SBDisconnectCOM(*)
{
	global DeviceDiskonnect,Attempt
	DeviceDiskonnect:=true
	Attempt:=true
	DisconnectCOM()
}
DisconnectCOM(*)
{
	global
	Device.Diskonnect:=true
	_text_.Text:=COMPort "`n`t`tОтключен"
	SetMBMStatusBar()
	StBar.SetText(COMPort " отключен")
	MainGui.Title:="COM Terminal v" Version
}

ContinueScrol(*)
{
	_List_.Modify(0,"-Select")
	length:=SendMessage(0x0E,,,,_InText_) ; WM_GETTEXTLENGTH
	SendMessage(0xB1,length,length,,_InText_) ; EM_SETSEL
}

Update(*)
{
	static E_Text_start:=Buffer(4)
	static E_Text_end:=Buffer(4)
	SendMessage(0xB0,E_Text_start.Ptr,E_Text_end.Ptr,,_InText_) ; EM_GETSEL
	length:=SendMessage(0x0E,,,,_InText_) ; WM_GETTEXTLENGTH

	ListSelected:=_List_.GetNext()
	_List_.Delete()
	_InText_.Value:=""
	if ListSelected
		_List_.Add("Icon" ICON_EMPTY " Select Focus")
	if (NumGet(E_Text_start,"Int")!=length)
	{
		_InText_.Value:="  `n"
		SendMessage(0xB1,1,1,,_InText_) ; EM_SETSEL
	}
}

ClearBuf(*)
{
	global DoClearBuf
	SetTimer RunClearBuf,100
}
RunClearBuf()
{
	Critical
	if ParsingRun
		return
	SetTimer RunClearBuf,0
	DoClearBuf:=false
	Device.Package:=[]
	Device.TimeStamp:=[]
	_List_.Delete()
	_InText_.Value:=""
	OnRecieve(Device,1)
}

StopProcessing(*)
{
	global StopProc
	StopProc:=true
}

ToSYM(*)
{
	global LastFormat,PrevSDTSValue,PrevSDTSValueF
	VisElems(Dec_Elems,false)
	PrevSDTSValue:=E_DataToSend.Value
	PrevSDTSValueF:=LastFormat

	ResetChooseDEC()
	if (LastFormat="HEX") ; hex to text
	{
		buf:=HEXstrToDATA(ZeroState.Visible?"0":"" E_DataToSend.Value,true)
		E_DataToSend.Value:=DATAtoSTR(buf)
	}
	else if (LastFormat="BIN") ; bin to text
	{
		buf:=BINstrToDATA(ZeroState.Visible?"0":"" E_DataToSend.Value)
		E_DataToSend.Value:=DATAtoSTR(buf)
	}
	else if (LastFormat="DEC") ; dec to text
	{
		buf:=DECToDATA(E_DataToSend.Value,true,ChoiceType,ChoiceSize)
		E_DataToSend.Value:=DATAtoSTR(buf)
	}
	if E_DataToSend.Value
	{
		PrevSDTSValue:=""
		PrevSDTSValueF:=""
	}
	ZeroState.Visible:=false
	LastFormat:="SYM"
}

ToDEC(*)
{
	VisElems(Dec_Elems)
	ZeroState.Visible:=false
}

ToHEX(*)
{
	global LastFormat,PrevSDTSValue,PrevSDTSValueF

	VisElems(Dec_Elems,false)
	ResetChooseDEC()

	if (PrevSDTSValueF!="")
	{
		LastFormat:=PrevSDTSValueF
		E_DataToSend.Value:=PrevSDTSValue
		PrevSDTSValue:=""
		PrevSDTSValueF:=""
	}
	if (LastFormat="SYM")
	{
		if (PrevSDTSValueF="HEX")
		{
			E_DataToSend.Value:=PrevSDTSValue
			PrevSDTSValue:=""
			PrevSDTSValueF:=""
		}
		else
		{
			buf:=STRToDATA(E_DataToSend.Value)
			E_DataToSend.Value:=DATAtoHEX(buf,,,,true)
		}
	}
	else if (LastFormat="DEC")
	{
		buf:=DECToDATA(Number(E_DataToSend.Value),true,ChoiceType,ChoiceSize)
		E_DataToSend.Value:=DATAtoHEX(buf,,,,true)
	}
	else if (LastFormat="BIN")
	{
		buf:=BINstrToDATA(E_DataToSend.Value)
		E_DataToSend.Value:=DATAtoHEX(buf,,,,true)
	}
	LastFormat:="HEX"
	tmp1:=RegExReplace(E_DataToSend.Value,"m)\s","",&Found)
	if (strlen(tmp1)&1)
		ZeroState.Visible:=true
	else
		ZeroState.Visible:=false
}

ToBIN(*)
{
	global LastFormat,PrevSDTSValue,PrevSDTSValueF
	VisElems(Dec_Elems,false)
	ResetChooseDEC()

	if (PrevSDTSValueF!="")
	{
		LastFormat:=PrevSDTSValueF
		E_DataToSend.Value:=PrevSDTSValue
		PrevSDTSValue:=""
		PrevSDTSValueF:=""
	}
	if (LastFormat="SYM")
	{
		if (PrevSDTSValueF="BIN")
		{
			E_DataToSend.Value:=PrevSDTSValue
			PrevSDTSValue:=""
			PrevSDTSValueF:=""
		}
		else
		{
			buf:=STRToDATA(E_DataToSend.Value)
			E_DataToSend.Value:=DATAtoBIN(buf)
		}
	}
	else if (LastFormat="DEC")
	{
		buf:=DECToDATA(Number(E_DataToSend.Value),true,ChoiceType,ChoiceSize)
		E_DataToSend.Value:=DATAtoBIN(buf)
	}
	else if (LastFormat="HEX")
	{
		buf:=HEXstrToDATA(E_DataToSend.Value)
		E_DataToSend.Value:=DATAtoBIN(buf,,,true)
	}
	LastFormat:="BIN"
	tmp1:=RegExReplace(E_DataToSend.Value,"m)\s","",&Found)
	if (Mod(strlen(tmp1),8))
		ZeroState.Visible:=true
	else
		ZeroState.Visible:=false
}

ResetChooseDEC()
{
	DECU.Value:=false
	DECS.Value:=false
	DECF.Value:=false
	DEC1.Value:=false
	DEC2.Value:=false
	DEC4.Value:=false
	DEC8.Value:=false
	DEC1.Enabled:=true
	DEC2.Enabled:=true
	global PrevDTSValue,PrevDTSValueF
	PrevDTSValueF:=""
	PrevDTSValue:=""
}

ChooseDEC(GuiCtrlObj,*)
{
	if (GuiCtrlObj=DECU)
	{
		DEC1.Enabled:=true
		DEC2.Enabled:=true
	}
	else if (GuiCtrlObj=DECS)
	{
		DEC1.Enabled:=true
		DEC2.Enabled:=true
	}
	else if (GuiCtrlObj=DECF)
	{
		DEC1.Enabled:=false
		DEC2.Enabled:=false
		if (DEC1.Value or DEC2.Value)
		{
			DEC1.Value:=false
			DEC2.Value:=false
			DEC4.Value:=true
		}
	}
	ConvertToDEC()
}

ConvertToDEC(*)
{
	global PrevDTSValue,PrevDTSValueF,LastFormat,ChoiceSize,ChoiceType

	if (!DECU.Value and !DECS.Value and !DECF.Value) or (!DEC1.Value and !DEC2.Value and !DEC4.Value and !DEC8.Value)
		return
	if (!PrevDTSValue and !PrevDTSValueF)
	{
		PrevDTSValue:=E_DataToSend.Value
		PrevDTSValueF:=LastFormat
	}

	LastFormat:="DEC" ;DECU.Value?"DECU":DECS.Value?"DECS":DECF.Value?"DECF":""
	ChoiceSize:=DEC1.Value?1:DEC2.Value?2:DEC4.Value?4:DEC8.Value?8:0
	if (DECU.Value or DECS.Value)
	{
		U:=DECU.Value?"U":""
		if (ChoiceSize=1)
			ChoiceType:=U "Char"
		else if (ChoiceSize=2)
			ChoiceType:=U "Short"
		else if (ChoiceSize=4)
			ChoiceType:=U "Int"
		else if (ChoiceSize=8)
			ChoiceType:=U "Int64"
	}
	if DECF.Value
	{
		if (ChoiceSize=4)
			ChoiceType:="Float"
		else if (ChoiceSize=8)
			ChoiceType:="Double"
	}

	if (PrevDTSValueF="SYM")
	{
		buf:=Copy8(STRToDATA(PrevDTSValue),true)
		E_DataToSend.Value:=NumGet(buf,ChoiceType)
	}
	else if (PrevDTSValueF="HEX")
	{
		buf:=Copy8(HEXstrToDATA(ZeroState.Visible?"0":"" PrevDTSValue))
		E_DataToSend.Value:=NumGet(buf,ChoiceType)
	}
	else if (PrevDTSValueF="BIN")
	{
		buf:=Copy8(BINstrToDATA(ZeroState.Visible?"0":"" E_DataToSend.Value),true)
		E_DataToSend.Value:=NumGet(buf,ChoiceType)
	}
}

Copy8(buf,sw:=false)
{
	b:=Buffer(8,0)
	s:=buf.size>8?8:buf.size
	if !sw
		loop s
			NumPut("UChar",NumGet(buf,a_index-1,"UChar"),b,a_index-1)
	if sw
		loop s
			NumPut("UChar",NumGet(buf,s-a_index,"UChar"),b,a_index-1)
	return b
}

DATAtoHEX(buf,st:=0,size:=buf.size,sw:=0,sp:=0,zr:=false)
{
	hex:=""
	loop size
		hex.=format("{:02X}",NumGet(buf,(sw?(size-a_index):(st+a_index-1)),"UChar")) . ((sp and a_index!=size)?" ":"")
	if zr
	{
		cp:=RegExMatch(hex,"[^0]")
		hex:=SubStr(hex,cp)
		if (StrLen(hex)&1)
			hex:="0" hex
		if (hex="")
			hex:="00"
	}
	return hex
}

DATAtoBIN(buf,st:=0,size:=buf.size,sw:=0,zr:=false)
{
	bin:=""
	loop size
	{
		h:=NumGet(buf,(sw?((st+size)-a_index):(st+a_index-1)),"UChar")
		r:=(a_index=size)?"":" "
		loop 8
		{
			r:=(h&1) . r
			h>>>=1
		}
		bin.= r
	}
	if (zr and StrLen(bin)>8)
		bin:=RegExReplace(bin,"00000000 ","")
	return bin
}

DATAtoSTR(buf)
{
	return DeCodeStr(buf,CodePage)
}

STRToDATA(str)
{
	return CodeStr(str,CodePage)
}

DECToDATA(Val,swap:=false,dtype:="UInt64",size:=8)
{
	buf:=Buffer(size)
	NumPut(dtype,Val,buf)
	if swap
	{
		tmpbuf:=Buffer(size)
		NumPut(dtype,Val,tmpbuf)
		loop size
			NumPut("UChar",NumGet(tmpbuf,size-a_index,"UChar"),buf,a_index-1)
	}
	return buf
}

HEXstrToDATA(str,swap:=false)
{
	str:=RegExReplace(str,"m)[\s\r\n]","")
	size:=ceil(strlen(str)/2)
	if (strlen(str)&1)
		str:="0" str
	buf:=Buffer(size)
	loop size
	{
		Val:=Integer("0x" SubStr(str,1+2*(a_index-1),2))
		if !swap
			NumPut("UChar",Val,buf,size-a_index)
		else
			NumPut("UChar",Val,buf,a_index-1)
	}
	return buf
}

BINstrToDATA(str,swap:=false)
{
	str:=RegExReplace(str,"m)[\s\r\n]","")
	size:=ceil(strlen(str)/8)
	buf:=Buffer(size)
	loop size
	{
		Val:=Integer(SubStr(str,1+8*(a_index-1),8))
		if swap
			NumPut("UChar",BINtoDEC(Val),buf,size-a_index)
		else
			NumPut("UChar",BINtoDEC(Val),buf,a_index-1)
	}
	return buf
}

BINtoDEC(str)
{
	str:=RegExReplace(str,"m)[\s\r\n]","")
	r:=0
	size:=strlen(str)
	loop parse,str
		r|=((a_loopfield)<<(size-a_index))
	return r
}

SetFF(*)
{
	global FloatFormat
	InputBoxObj := InputBox("Поумолчанию = 6","Количество знаков после запятой",,FloatFormat)
	if InputBoxObj.Result="OK"
	{
		if IsInteger(InputBoxObj.Value)
		{
			tmp1:=Number(InputBoxObj.Value)
			FloatFormat:=tmp1
		}
		else
			Msgbox "Введено не корректное значение"
	}
}

SetCP(*)
{
	global CodePage
	InputBoxObj := InputBox("Кирилица = 1251`nUTF-8 = 65001","Кодовая страница",,CodePage)
	if InputBoxObj.Result="OK"
	{
		if (IsInteger(InputBoxObj.Value) and IsCodePageValid(Number(InputBoxObj.Value)))
			CodePage:=Number(InputBoxObj.Value)
		else
			Msgbox "Такой кодировки нет в вашей системе."
	}
}

IsCodePageValid(CP)
{
	return DllCall("Kernel32.dll\IsValidCodePage","UInt",CP)
}

EditFilter(*)
{
	global PrevSDTSValue,PrevSDTSValueF
	static E_Text_start:=Buffer(4)
	static E_Text_end:=Buffer(4)
	SendMessage(0xB0,E_Text_start.Ptr,E_Text_end.Ptr,,E_DataToSend) ; EM_GETSEL
	TPos:=NumGet(E_Text_start,"Int")

	if (LastFormat="SYM")
	{
		ZeroState.Visible:=false
		if E_DataToSend.Value
		{
			PrevSDTSValue:=""
			PrevSDTSValueF:=""
		}
	}
	else if (LastFormat="DEC")
	{
		ZeroState.Visible:=false
		E_DataToSend.Value:=RegExReplace(E_DataToSend.Value,"m),",".")
		E_DataToSend.Value:=RegExReplace(E_DataToSend.Value,"m)[^0-9.,-]","",&Found)
		E_DataToSend.Value:=RegExReplace(E_DataToSend.Value,"-","",&Minus,,DECU.Value?1:2)
		if DECF.Value
			DotPos:=RegExMatch(E_DataToSend.Value,"\.")
		else
			DotPos:=0
		Dots:=0
		if (DotPos or !DECF.Value)
			E_DataToSend.Value:=RegExReplace(E_DataToSend.Value,"\.","",&Dots,,DotPos+1)
		shft:=TPos-Found-Minus-Dots
		SendMessage(0xB1,shft,shft,,E_DataToSend) ; EM_SETSEL
		SendMessage(0xB7,,,,E_DataToSend) ; EM_SCROLLCARET
	}
	else if (LastFormat="HEX")
	{
		E_DataToSend.Value:=RegExReplace(E_DataToSend.Value,"m)[^0-9a-fA-F\s\r\n]","",&Found)
		shft:=TPos-Found
		SendMessage(0xB1,shft,shft,,E_DataToSend) ; EM_SETSEL
		SendMessage(0xB7,,,,E_DataToSend) ; EM_SCROLLCARET
		tmp1:=RegExReplace(E_DataToSend.Value,"m)\s","",&Found)
		if (strlen(tmp1)&1)
			ZeroState.Visible:=true
		else
			ZeroState.Visible:=false
	}
	else if (LastFormat="BIN")
	{
		E_DataToSend.Value:=RegExReplace(E_DataToSend.Value,"m)[^01\s\r\n]","",&Found)
		shft:=TPos-Found
		SendMessage(0xB1,shft,shft,,E_DataToSend) ; EM_SETSEL
		SendMessage(0xB7,,,,E_DataToSend) ; EM_SCROLLCARET
		tmp1:=RegExReplace(E_DataToSend.Value,"m)\s","",&Found)
		if (Mod(strlen(tmp1),8))
			ZeroState.Visible:=true
		else
			ZeroState.Visible:=false
	}
}

ChangeValue(oCtrl,*)
{
	Type:=SubStr(oCtrl.Name,StrLen(oCtrl.Name)-2,3)
	if (Type="DEC")
		ChangeValueDEC(oCtrl)
	else if (Type="HEX")
		ChangeValueHEX(oCtrl)
	else if (Type="BIN")
		ChangeValueBIN(oCtrl)
	else
		ChangeValueFloat(oCtrl)
}

ChangeValueDEC(oCtrl,*)
{
	oGui:=oCtrl.GUI
	static E_Text_start:=Buffer(4)
	static E_Text_end:=Buffer(4)
	SendMessage(0xB0,E_Text_start.Ptr,E_Text_end.Ptr,,oCtrl) ; EM_GETSEL
	TPos:=NumGet(E_Text_start,"Int")
;	oCtrl.Value:=RegExReplace(oCtrl.Value,"m)[^0-9]","",&Found)
	oCtrl.Value:=RegExReplace(oCtrl.Value,"m),",".")
	oCtrl.Value:=RegExReplace(oCtrl.Value,"m)[^0-9.-]","",&Found)
	oCtrl.Value:=RegExReplace(oCtrl.Value,"-","",&Minus,,DECU.Value?1:2)
	shft:=TPos-Found
	SendMessage(0xB1,shft,shft,,oCtrl) ; EM_SETSEL
	SendMessage(0xB7,,,,oCtrl) ; EM_SCROLLCARET
	if (oCtrl.Value="")
	{
		oCtrl.Value:=0
		SendMessage(0xB1,0,1,,oCtrl) ; EM_SETSEL
	}
	Real:=InStr(oCtrl.Value,".")
	if oCtrl.HasOwnProp("isFloat")
		Real:=oCtrl.isFloat
	if Real
		buf:=DECToDATA(oCtrl.Value,false,"Float",4)
	else
		buf:=DECToDATA(oCtrl.Value,false,"Int",4)
	Name:=SubStr(oCtrl.Name,1,StrLen(oCtrl.Name)-3)
	Try
	{
		oGui.__Item[Name "HEX"].Value:=DATAtoHEX(buf,,,true,,true)
	}
	Try
	{
		oGui.__Item[Name "BIN"].Value:=DATAtoBIN(buf,,,true,true)
	}
	if oGui.HasOwnProp("SubFunc")
		%oGui.SubFunc%()
}

ChangeValueHEX(oCtrl,*)
{
	oGui:=oCtrl.GUI
	static E_Text_start:=Buffer(4)
	static E_Text_end:=Buffer(4)
	SendMessage(0xB0,E_Text_start.Ptr,E_Text_end.Ptr,,oCtrl) ; EM_GETSEL
	TPos:=NumGet(E_Text_start,"Int")
	oCtrl.Value:=RegExReplace(oCtrl.Value,"m)[^0-9a-fA-F]","",&Found)
	shft:=TPos-Found
	SendMessage(0xB1,shft,shft,,oCtrl) ; EM_SETSEL
	SendMessage(0xB7,,,,oCtrl) ; EM_SCROLLCARET
	if (oCtrl.Value="")
	{
		oCtrl.Value:=0
		SendMessage(0xB1,0,1,,oCtrl) ; EM_SETSEL
	}
	Name:=SubStr(oCtrl.Name,1,StrLen(oCtrl.Name)-3)
	Real:=false
	if oCtrl.HasOwnProp("isFloat")
		Real:=oCtrl.isFloat
	buf:=HEXstrToDATA(oCtrl.Value)
	Try
	{
		if Real
			oGui.__Item[Name "DEC"].Value:=NumGet(buf,0,"Float")
		else
			oGui.__Item[Name "DEC"].Value:=Integer("0x" oCtrl.Value)
	}
	Try
	{
		oGui.__Item[Name "BIN"].Value:=DATAtoBIN(buf,,,true,true)
	}
	if oGui.HasOwnProp("SubFunc")
		%oGui.SubFunc%()
}

ChangeValueBIN(oCtrl,*)
{
	oGui:=oCtrl.GUI
	static E_Text_start:=Buffer(4)
	static E_Text_end:=Buffer(4)
	SendMessage(0xB0,E_Text_start.Ptr,E_Text_end.Ptr,,oCtrl) ; EM_GETSEL
	TPos:=NumGet(E_Text_start,"Int")
	oCtrl.Value:=RegExReplace(oCtrl.Value,"m)[^01 ]","",&Found)
	shft:=TPos-Found
	SendMessage(0xB1,shft,shft,,oCtrl) ; EM_SETSEL
	SendMessage(0xB7,,,,oCtrl) ; EM_SCROLLCARET
	if (oCtrl.Value="")
	{
		oCtrl.Value:=0
		SendMessage(0xB1,0,1,,oCtrl) ; EM_SETSEL
	}
	Name:=SubStr(oCtrl.Name,1,StrLen(oCtrl.Name)-3)
	Real:=false
	if oCtrl.HasOwnProp("isFloat")
		Real:=oCtrl.isFloat
	buf:=BINstrToDATA(oCtrl.Value)
	Try
	{
		if Real
			oGui.__Item[Name "DEC"].Value:=NumGet(buf,0,"Float")
		else
			oGui.__Item[Name "DEC"].Value:=Integer("0x" DATAtoHEX(buf))
	}
	Try
	{
		oGui.__Item[Name "HEX"].Value:=DATAtoHEX(buf,,,,,true)
	}
	if oGui.HasOwnProp("SubFunc")
		%oGui.SubFunc%()
}

ChangeValueFloat(oCtrl,*)
{
	oGui:=oCtrl.GUI
	static E_Text_start:=Buffer(4)
	static E_Text_end:=Buffer(4)
	SendMessage(0xB0,E_Text_start.Ptr,E_Text_end.Ptr,,oCtrl) ; EM_GETSEL
	TPos:=NumGet(E_Text_start,"Int")
	Found:=0
	Minus:=0
	oCtrl.Value:=RegExReplace(oCtrl.Value,"m),",".")
	oCtrl.Value:=RegExReplace(oCtrl.Value,"m)[^0-9.,-]","",&Found)
	oCtrl.Value:=RegExReplace(oCtrl.Value,"-","",&Minus,,DECU.Value?1:2)
	DotPos:=RegExMatch(oCtrl.Value,"\.")
	Dots:=0
	if DotPos
		oCtrl.Value:=RegExReplace(oCtrl.Value,"\.","",&Dots,,DotPos+1)
	shft:=TPos-Found-Minus-Dots
	SendMessage(0xB1,shft,shft,,oCtrl) ; EM_SETSEL
	SendMessage(0xB7,,,,oCtrl) ; EM_SCROLLCARET
	if (oCtrl.Value="")
	{
		oCtrl.Value:=0
		SendMessage(0xB1,0,1,,oCtrl) ; EM_SETSEL
	}
	if oGui.HasOwnProp("SubFunc")
		%oGui.SubFunc%()
}

ChangeMBMAdd(GuiCtrlObj:=unset,Info:=unset,PT:=unset)
{
	if (MBMAddGui.__Item["MBM_Command"].Value=5 or MBMAddGui.__Item["MBM_Command"].Value=6)
	{
		MBMAddGui.__Item["MBM_RegNumDEC"].Value:=1
		MBMAddGui.__Item["MBM_RegNumHEX"].Value:="01"
	}
	Num:=MBMAddGui.__Item["MBM_RegNumDEC"].Value
	NuB:=Num*2
	StB:=MBMAddGui.__Item["MBM_StartByte"].Value

	NewTypes:="MBMTypes"
	if (Num=1 or StB+4>NuB)
		NewTypes:="MBMTypes2"
	if (StB+2>NuB)
		NewTypes:="MBMTypes3"
	MBMAddGui.__Item["MBM_Type"].Visible:=StB<Nub
	;MBMTypes MBMTypes2 MBMTypes3
	static PrevTypes:="MBMTypes2"
	if IsSet(PT)
		PrevTypes:=PT
	if (PrevTypes!=NewTypes)
	{
		PrevTypes:=NewTypes
		MBMAddGui.__Item["MBM_Type"].Delete()
		MBMAddGui.__Item["MBM_Type"].Add(%NewTypes%)
	}
	Vis:=MBMAddGui.__Item["MBM_Type"].Value and MBMAddGui.__Item["MBM_Type"].Visible
	static LastVisible:=""
	if (MBMAddGuiAdd.Visible)
		LastVisible:=MBMAddGuiAdd
	if (MBMAddGuiMod.Visible)
		LastVisible:=MBMAddGuiMod
	LastVisible.Visible:=Vis
}

MBMEditFilter(oCtrl,*)
{
	static E_Text_start:=Buffer(4)
	static E_Text_end:=Buffer(4)
	SendMessage(0xB0,E_Text_start.Ptr,E_Text_end.Ptr,,oCtrl) ; EM_GETSEL
	TPos:=NumGet(E_Text_start,"Int")
	if (_MBMList_.Column=8) ; DataType
	{
		oCtrl.Value:=RegExReplace(oCtrl.Value,"m),",".")
		oCtrl.Value:=RegExReplace(oCtrl.Value,"m)[^0-9.,-]","",&Found)
		oCtrl.Value:=RegExReplace(oCtrl.Value,"-","",&Minus,,DECU.Value?1:2)
		DotPos:=RegExMatch(oCtrl.Value,"\.")
		Dots:=0
		if DotPos
			oCtrl.Value:=RegExReplace(oCtrl.Value,"\.","",&Dots,,DotPos+1)
		if (oCtrl.Value="")
			return
		shft:=TPos-Found-Minus-Dots
		SendMessage(0xB1,shft,shft,,oCtrl) ; EM_SETSEL
		SendMessage(0xB7,,,,oCtrl) ; EM_SCROLLCARET
	}
	else if (_MBMList_.Column=9) ; HEX
	{
		oCtrl.Value:=RegExReplace(oCtrl.Value,"m)[^0-9a-fA-F\s\r\n]","",&Found)
		shft:=TPos-Found
		SendMessage(0xB1,shft,shft,,oCtrl) ; EM_SETSEL
		SendMessage(0xB7,,,,oCtrl) ; EM_SCROLLCARET
		tmp1:=RegExReplace(oCtrl.Value,"m)\s","",&Found)
	}
	else if (_MBMList_.Column=10) ; BIN
	{
		oCtrl.Value:=RegExReplace(oCtrl.Value,"m)[^01\s\r\n]","",&Found)
		shft:=TPos-Found
		SendMessage(0xB1,shft,shft,,oCtrl) ; EM_SETSEL
		SendMessage(0xB7,,,,oCtrl) ; EM_SCROLLCARET
		tmp1:=RegExReplace(oCtrl.Value,"m)\s","",&Found)
	}
}

SubmitAll(*)
{
	global Stgs,Filtr,AddCSLenght
	Stgs:=MainGui.Submit(false)
	Stgs.Polynom:=Integer("0x" Stgs.Polynom)
	Stgs.InitVal:=Integer("0x" Stgs.InitVal)
	Stgs.XorOut:=Integer("0x" Stgs.XorOut)
	Filtr:=FiltGui.Submit(false)
	Filtr._AddresHEX:=Integer("0x" Filtr._AddresHEX)
	Filtr._CommandHEX:=Integer("0x" Filtr._CommandHEX)
	Filtr._ByteHEX:=Integer("0x" Filtr._ByteHEX)
	if !IsNumber(Filtr.FloatFilter)
		Filtr.FloatFilter:=0
	AddCSLenght:=(Stgs.AddCS>2 ? 2:Stgs.AddCS-1)
	if (!Stgs.AutoSkip or !isNumber(Stgs.MaxPackageLength))
		Stgs.MaxPackageLength:=1000000
	Stgs.MaxPackageLength:=abs(Stgs.MaxPackageLength)
}

AddCSSelect(*)
{
	global Filtr
	SubmitAll()

	static SavePosY,SavePosH,a:=E_DataToSend.GetPos(,&SavePosY,,&SavePosH)
	static SavePosZY,a:=ZeroState.GetPos(,&SavePosZY)

	if (Stgs.AddCS>=4)
	{
		VisElems(Filt_Elems)

		Filtr._CommandDEC:=Filtr._CommandRTU
		if (Filtr._CommandRTU>6)
			Filtr._CommandDEC+=8
		FiltGui.__Item["_CommandDEC"].Value:=Filtr._CommandDEC
		FiltGui.__Item["_CommandHEX"].Value:=format("{:X}",Filtr._CommandDEC)
	}
	else
		VisElems(Filt_Elems,false)
	if (Stgs.AddCS=1)
	{
		FiltGui.__Item["_CRC_EN"].Visible:=false
		FiltGui.__Item["_CRC_DIS"].Visible:=false
	}
	else
	{
		FiltGui.__Item["_CRC_EN"].Visible:=true
		FiltGui.__Item["_CRC_DIS"].Visible:=true
	}

	if (Stgs.AddCS=2 or Stgs.AddCS=3)
	{
		VisElems(CRC_Elems)
		if (MainGui.__Item["ChoiceCSType"].Value=1)
			VisElems(Polinom_Elems,false)
		else
			VisElems(Polinom_Elems)
	}
	else
	{
		VisElems(CRC_Elems,false)
		VisElems(Polinom_Elems,false)
	}

	if (Stgs.AddCS=5)
	{
		RTU_Elems[19].GetPos(,&Y1:=0,,&H1:=0)
		RTU_Elems[20].GetPos(,&Y2:=0)
		Y:=Y1+H1
		H:=Y2-Y-4
		E_DataToSend.Move(,Y,,H)
		ZeroState.Move(,Y+2)
		VisElems(RTU_Elems)
		VisElems(RTU_E_Coil,false)
		DisElems(RTU_E_Reg)
		DisElems(RTU_E_Val)
		if (Stgs.RTU_Command>0 and Stgs.RTU_Command<5)
		{
			DisElems(RTU_E_Reg,false)
		}
		if (Stgs.RTU_Command=5 or Stgs.RTU_Command=6)
		{
			DisElems(RTU_E_Val,false)
			if (Stgs.RTU_Command=5)
				VisElems(RTU_E_Coil)
		}
		if (Stgs.RTU_Command=7 or Stgs.RTU_Command=8)
		{
			DisElems(RTU_E_Reg,false)
			DisElems(RTU_E_Val,false)
			VisElems(RTU_E_Coil,false)
		}
	}
	else
	{
		E_DataToSend.Move(,SavePosY,,SavePosH)
		ZeroState.Move(,SavePosY+2)
		VisElems(RTU_Elems,false)
		DisElems(RTU_E_Val,false)
		if (Stgs.AddCS=4)
			RTU_Elems[23].Visible:=true
	}
}

SBSendData(GuiCtrlObj:=0, Info:=0)
{
	global Stgs
	SubmitAll()
	DataToSend:=E_DataToSend.Value
	AddCS:=Stgs.AddCS
	RTU_SlaveAdress:=Stgs.RTU_SlaveAdressDEC
	RTU_Command:=Stgs.RTU_Command
	RTU_StartReg:=Stgs.RTU_StartRegDEC
	RTU_RegNum:=Stgs.RTU_RegNumDEC
	ChoiceFormat:=Stgs.ChoiceFormat
	BeliveMe:=Stgs.BeliveMe

	global MBMNext
	if !GuiCtrlObj
	{
		if MBMChaValGui.HasOwnProp("MBMNewVal")
		{
			AddCS:=4
			DataToSend:=FormReqest(MBMChaValGui.MBMItem[1]
									,MBMChaValGui.MBMItem[2]
									,MBMChaValGui.MBMNewVal
									,MBMChaValGui.Column)
			ChoiceFormat:=3 ;HEX
			MBMChaValGui.MBMNewVal:=unset
		}
		else if (MBMRun and MBMSendID and MBMap.Has(MBMSendID))
		{
			if (MBMModeC=MBMMode_.Master)
			{
				AddCS:=5
				Info:=GetMBMInfo(MBMSendID)
				RTU_SlaveAdress:=Info.Address
				RTU_Command:=Info.Command
				RTU_StartReg:=Info.MBReg
				RTU_RegNum:=Info.MBNum
				if (RTU_Command>4)
				{
					MBMNext:=1
					Return
				}
			}
			else if (MBMModeC=MBMMode_.Slave)
			{
				AddCS:=4
				Info:=GetMBMInfo(MBMSendID)
				DataToSend:=MBMSlave[Info.Address].FormResponse(MBMSendID)
				ChoiceFormat:=3 ;HEX
			}
		}
	}

	if (AddCS=5)
	{
		if (RTU_Command>0 and RTU_Command<5)
		{
			size_to_send:=6
			VarDataToSend:=buffer(size_to_send+AddCSLenght)
			NumPut("UChar",RTU_SlaveAdress,VarDataToSend,0)
			NumPut("UChar",RTU_Command,VarDataToSend,1)
			NumPut("UShort",SwapByte(RTU_StartReg),VarDataToSend,2)
			NumPut("UShort",SwapByte(RTU_RegNum),VarDataToSend,4)
			NumPut("UShort",CRC_RTU(VarDataToSend,size_to_send),VarDataToSend,size_to_send)
		}
		else if (RTU_Command=5 or RTU_Command=6)
		{
			size_to_send:=6
			VarDataToSend:=buffer(size_to_send+AddCSLenght)
			NumPut("UChar",RTU_SlaveAdress,VarDataToSend,0)
			NumPut("UChar",RTU_Command,VarDataToSend,1)
			NumPut("UShort",SwapByte(RTU_StartReg),VarDataToSend,2)

			if (ChoiceFormat=1) ;text
				VarDataToSend_tmp:=STRToDATA(DataToSend)
			else if (ChoiceFormat=2) ;DEC
				VarDataToSend_tmp:=DECToDATA(DataToSend,true,ChoiceType,ChoiceSize)
			else if (ChoiceFormat=3) ;HEX
				VarDataToSend_tmp:=HEXstrToDATA(DataToSend,true)
			else if (ChoiceFormat=4) ;BIN
				VarDataToSend_tmp:=BINstrToDATA(DataToSend)
			VarDataToSend_tmp.Size:=2
			NumPut("UShort",numget(VarDataToSend_tmp,0,"UChar"),VarDataToSend,4)
			NumPut("UShort",numget(VarDataToSend_tmp,1,"UChar"),VarDataToSend,5)
			NumPut("UShort",CRC_RTU(VarDataToSend,size_to_send),VarDataToSend,size_to_send)
		}
		else if (RTU_Command=7 or RTU_Command=8)
		{
			if (RTU_Command=7)
			{
				Command:=15
				ByteNum:=ceil(RTU_RegNum/8)
				size_to_send:=7+ByteNum
			}
			else
			{
				Command:=16
				ByteNum:=RTU_RegNum*2
				size_to_send:=7+ByteNum
			}
			VarDataToSend:=buffer(size_to_send+AddCSLenght)
			NumPut("UChar",RTU_SlaveAdress,VarDataToSend,0)
			NumPut("UChar",Command,VarDataToSend,1)
			NumPut("UShort",SwapByte(RTU_StartReg),VarDataToSend,2)
			NumPut("UShort",SwapByte(RTU_RegNum),VarDataToSend,4)
			NumPut("UChar",ByteNum,VarDataToSend,6)
			if (ChoiceFormat=1) ;text
				VarDataToSend_tmp:=STRToDATA(DataToSend)
			else if (ChoiceFormat=2) ;DEC
				VarDataToSend_tmp:=DECToDATA(DataToSend,true,ChoiceType,ChoiceSize)
			else if (ChoiceFormat=3) ;HEX
				VarDataToSend_tmp:=HEXstrToDATA(DataToSend,true)
			else if (ChoiceFormat=4) ;BIN
				VarDataToSend_tmp:=BINstrToDATA(DataToSend)
			tmp1:=VarDataToSend_tmp.size
			VarDataToSend_tmp.size:=ByteNum
			if (tmp1<ByteNum)
				loop (ByteNum-tmp1)
					NumPut("UChar",0,VarDataToSend_tmp,tmp1+a_index-1)
			loop ByteNum
				NumPut("UChar",numget(VarDataToSend_tmp,a_index-1,"UChar"),VarDataToSend,a_index+6)
			NumPut("UShort",CRC_RTU(VarDataToSend,size_to_send),VarDataToSend,size_to_send)
		}
		if (RTU_Command>4 and !BeliveMe)
			return
		else if (RTU_Command>4 and BeliveMe)
			MainGui.__Item["BeliveMe"].Value:=false
	}
	else if (AddCS=4)
	{
		if (ChoiceFormat=1) ;text
			VarDataToSend:=STRToDATA(DataToSend)
		else if (ChoiceFormat=2) ;dec
			VarDataToSend:=DECToDATA(DataToSend,true,ChoiceType,ChoiceSize)
		else if (ChoiceFormat=3) ;HEX
			VarDataToSend:=HEXstrToDATA(DataToSend,true)
		else if (ChoiceFormat=4) ;BIN
			VarDataToSend:=BINstrToDATA(DataToSend)
		size_to_send:=VarDataToSend.size
		VarDataToSend.size+=AddCSLenght
		NumPut("UShort",CRC_RTU(VarDataToSend,size_to_send),VarDataToSend,size_to_send)
	}
	else
	{
		if (ChoiceFormat=1) ;text
			VarDataToSend:=STRToDATA(DataToSend)
		else if (ChoiceFormat=2) ;dec
			VarDataToSend:=DECToDATA(DataToSend,true,ChoiceType,ChoiceSize)
		else if (ChoiceFormat=3) ;HEX
			VarDataToSend:=HEXstrToDATA(DataToSend,true)
		else if (ChoiceFormat=4) ;BIN
			VarDataToSend:=BINstrToDATA(DataToSend)
		size_to_send:=VarDataToSend.size
		if (AddCS>1)
		{
			VarDataToSend.size+=AddCSLenght
			NumPut(AddCS=2?"UChar":"UShort",CRC16(VarDataToSend,size_to_send,(Stgs.ChoiceCSType=1),Stgs.Polynom,Stgs.InitVal,Stgs.Revin,Stgs.RevOut,Stgs.XorOut,Stgs.RevPoly),VarDataToSend,size_to_send)
		}
	}
	if !size_to_send
		return
	size:=size_to_send+AddCSLenght
	if (size>1024)
	{
		StBar.SetText("Слишком много данных для отправки. " size " byte.")
		return
	}
	static SendedScsfl:=true
	if (SearchAddress and SendedScsfl)
	{
		if (RTU_SlaveAdress>=254)
		{
			FindAddress()
			if FirstFound
				MainGui.__Item["RTU_SlaveAdressDEC"].Value:=FirstFound
		}
		else
		{
			RTU_SlaveAdress+=1
			MainGui.__Item["RTU_SlaveAdressDEC"].Value:=RTU_SlaveAdress
		}
	}
	if (ScanRegs and SendedScsfl)
	{
		RTU_StartReg+=1
		MainGui.__Item["RTU_StartRegDEC"].Value:=RTU_StartReg
	}
	SendedScsfl:=Device.SendData(VarDataToSend,size)

	sended:="Отправлено: "
	loop size
	{
		if (a_index>100)
			break
		sended.=format("{:02X}",NumGet(VarDataToSend,a_index-1,"UChar")) " "
	}
	StBar.SetText(sended (SendedScsfl ? "" : "  Не смог отправить, порт занят работой."))
}

SBSendDataR(*)
{
	global Stgs,RepeatSend,SearchAddress,ScanRegs
	SubmitAll()
	RepeatSend:=!RepeatSend
	if RepeatSend
	{
		MainGui.__Item["SBCyckle"].Text:="Стоп"
		oCtrl:=MainGui.__Item["Interval"]
		static E_Text_start:=Buffer(4)
		static E_Text_end:=Buffer(4)
		SendMessage(0xB0,E_Text_start.Ptr,E_Text_end.Ptr,,oCtrl) ; EM_GETSEL
		TPos:=NumGet(E_Text_start,"Int")
		oCtrl.Value:=RegExReplace(oCtrl.Value,"m)[^0-9]","",&Found)
		shft:=TPos-Found
		SendMessage(0xB1,shft,shft,,oCtrl) ; EM_SETSEL
		SendMessage(0xB7,,,,oCtrl) ; EM_SCROLLCARET
		if (oCtrl.Value="")
			oCtrl.Value:=0
		Stgs.Interval:=oCtrl.Value
		SetTimer SBSendData,Stgs.Interval
		oCtrl.Value:=oCtrl.Value "ms"
	}
	else
	{
		SetTimer SBSendData,0
		MainGui.__Item["SBCyckle"].Text:="Циклично"
		if (SearchAddress and FirstFound)
			MainGui.__Item["RTU_SlaveAdressDEC"].Value:=FirstFound
		SearchAddress:=false
		ScanRegs:=false
		RTU_Elems[1].Text:="Найти"
		RTU_Elems[24].Text:="Скан"
	}
}

FindAddress(*)
{
	global Stgs,SearchAddress,FirstFound
	SubmitAll()
	if !SearchAddress
	{
		SearchAddress:=true
		if (!Stgs.RTU_SlaveAdressDEC or Stgs.RTU_SlaveAdressDEC>=254)
		{
			Stgs.RTU_SlaveAdressDEC:=1
			MainGui.__Item["RTU_SlaveAdressDEC"].Value:=1
		}
		FirstFound:=0
		RTU_Elems[1].Text:="Стоп"
		if !RepeatSend
			SBSendDataR()
	}
	else
	{
		SearchAddress:=false
		RTU_Elems[1].Text:="Найти"
		if RepeatSend
			SBSendDataR()
		if FirstFound
			MainGui.__Item["RTU_SlaveAdressDEC"].Value:=FirstFound
	}
}

ScanRegister(*)
{
	global Stgs,ScanRegs
	SubmitAll()
	if !ScanRegs
	{
		ScanRegs:=true
		if (!Stgs.RTU_StartRegDEC)
		{
			Stgs.RTU_StartRegDEC:=1
			MainGui.__Item["RTU_StartRegDEC"].Value:=1
		}
		RTU_Elems[24].Text:="Стоп"
		if !RepeatSend
			SBSendDataR()
	}
	else
	{
		ScanRegs:=false
		RTU_Elems[24].Text:="Найти"
		if RepeatSend
			SBSendDataR()
	}
}

CoilON(*)
{
	global Stgs,LastFormat
	loop ChoiceFormat_Elems.Length
		ChoiceFormat_Elems[a_index].Value:=false
	ChoiceFormat_Elems[3].Value:=true
	LastFormat:="HEX"
	MainGui.__Item["BeliveMe"].Value:=true
	E_DataToSend.Value:="FF00"
	Stgs.ChoiceFormat:=3
}
CoilOFF(*)
{
	global Stgs,LastFormat
	loop ChoiceFormat_Elems.Length
		ChoiceFormat_Elems[a_index].Value:=false
	LastFormat:="HEX"
	ChoiceFormat_Elems[3].Value:=true
	MainGui.__Item["BeliveMe"].Value:=true
	E_DataToSend.Value:="0000"
	Stgs.ChoiceFormat:=3
}

MainGui_Size(GuiObj,MinMax,NewW,NewH)
{
	static PrevW:=0,PrevH:=0,tmp1:=GuiObj.GetClientPos(,,&PrevW,&PrevH)
	static tmp1:=MainGroupBox.GetPos(,,&GrW:=0)
	static tmp2:=_List_.GetPos(,,&LiW:=0)
	static tmp3:=Progress.GetPos(,,&PrW:=0)
	static tmp4:=_InText_.GetPos(,,&InW:=0)
	static TrimW:=GrW-LiW-PrW-InW
	DeltaW:=NewW-PrevW
	DeltaH:=NewH-PrevH
	if (MinMax=-1)
		return

	MainGroupBox.GetPos(&GrX:=0,&GrY:=0,&GrW:=0,&GrH:=0)
	oGrW:=GrW
	MainGroupBox.Move(,,GrW+DeltaW,GrH+DeltaH)
	MainGroupBox.GetPos(&GrX:=0,&GrY:=0,&GrW:=0,&GrH:=0)

	Progress.GetPos(&PrX:=0,&PrY:=0,&PrW:=0,&PrH:=0)

	_List_.GetPos(&LiX:=0,&LiY:=0,&LiW:=0,&LiH:=0)
	LiW:=(GrW-PrW-TrimW)*(LiW/(oGrW-PrW-TrimW))
	_List_.Move(,,LiW,LiH+DeltaH)
	_List_.GetPos(&LiX:=0,&LiY:=0,&LiW:=0,&LiH:=0)

	Progress.GetPos(&PrX:=0,&PrY:=0,&PrW:=0,&PrH:=0)
	Progress.Move(LiX+LiW,,,PrH+DeltaH)
	Progress.GetPos(&PrX:=0,&PrY:=0,&PrW:=0,&PrH:=0)

	_InText_.GetPos(&InX:=0,&InY:=0,&InW:=0,&InH:=0)
	_InText_.Move(PrX+PrW,,GrW-(PrX+PrW-GrX)-TrimW/2,InH+DeltaH)

	SBContinueScrol.GetPos(,&oY)
	SBContinueScrol.Move(,oY+DeltaH)
	SBUpdate.GetPos(,&oY,&oW)
	SBUpdate.Move(,oY+DeltaH,oW+DeltaW)

	PrevW:=NewW
	PrevH:=NewH
}

MBMGui_Size(GuiObj,MinMax,NewW,NewH)
{
	static PrevW:=0,PrevH:=0,tmp1:=GuiObj.GetClientPos(,,&PrevW,&PrevH)
	DeltaW:=NewW-PrevW
	DeltaH:=NewH-PrevH
	if (MinMax=-1)
		return

	StMBMBar.GetPos(&LiX:=0,&LiY:=0,&LiW:=0,&LiH:=0)
	_MBMList_.Move(,,NewW,NewH-LiH)

	PrevW:=NewW
	PrevH:=NewH
}

HelpGui_Size(GuiObj,MinMax,NewW,NewH)
{
	static PrevW:=0,PrevH:=0,tmp1:=GuiObj.GetClientPos(,,&PrevW,&PrevH)
	DeltaW:=NewW-PrevW
	DeltaH:=NewH-PrevH
	if (MinMax=-1)
		return

	HelpTV.GetPos(&TVX:=0,&TVY:=0,&TVW:=0,&TVH:=0)
	HelpTV.Move(,,,TVH+DeltaH)
	HelpGui.TextMap[0].GetPos(&TpX:=0,&TpY:=0,&TpW:=0,&TpH:=0)
	HelpGui.TextMap[0].Move(,,TpW+DeltaW,TpH+DeltaH)

	PrevW:=NewW
	PrevH:=NewH
}

WM_MOUSEMOVE(wParam,lParam,msg,hwnd)
{
	thisGuiControl:=GuiCtrlFromHwnd(hwnd)
	if (thisGuiControl=Progress)
		SetCursor("SIZEWE")
}

WM_LBUTTONDOWN(wParam,lParam,msg,hwnd)
{
	global StartPosX,StartPosY
	X:=lParam&0xFFFF
	Y:=lParam>>16
	thisGuiControl:=GuiCtrlFromHwnd(hwnd)
	thisGui:=""
	if IsObject(thisGuiControl)
		thisGui:=thisGuiControl.GUI
	if (thisGui=MainGui and thisGuiControl=Progress)
	{
		MouseGetPos(&StartPosX,&StartPosY)
		SetTimer ResizeList,100
	}
}
ResizeList()
{
	MouseGetPos(&NewPosX,&NewPosY)
	DeltaX:=NewPosX-StartPosX
	DeltaY:=NewPosY-StartPosY

	static GrW:=0,LiX,LiW,PrX,PrW,InX,InW
	if !GrW
	{
		MainGroupBox.GetPos(&GrX:=0,&GrY:=0,&GrW:=0,&GrH:=0)
		_List_.GetPos(&LiX:=0,&LiY:=0,&LiW:=0,&LiH:=0)
		Progress.GetPos(&PrX:=0,&PrY:=0,&PrW:=0,&PrH:=0)
		_InText_.GetPos(&InX:=0,&InY:=0,&InW:=0,&InH:=0)
	}
	LnW:=LiW+DeltaX
	PnX:=PrX+DeltaX
	InnX:=InX+DeltaX
	InnW:=InW-DeltaX
	if (LnW<0)
	{
		LnW:=0
		PnX:=LiX
		InnX:=LiX+PrW
		InnW:=GrW-PrW-20
	}
	if (InnW<0)
	{
		LnW:=GrW-PrW-20
		PnX:=LiX+LnW
		InnX:=PnX+PrW
		InnW:=0
	}
	_List_.Move(,,LnW)
	Progress.Move(PnX,,,)
	_InText_.Move(InnX,,InnW)

	if !GetKeyState("LButton","P")
	{
		SetTimer ResizeList,0
		GrW:=0
	}
}

LV_SubitemHitTest(HLV)
{
	; HLV - ListView's HWND
	LVM_SUBITEMHITTEST:=0x1039
	POINT:=Buffer(8,0)
	; Get the current cursor position in screen coordinates
	DllCall("User32.dll\GetCursorPos","Ptr",POINT.Ptr)
	; Convert them to client coordinates related to the ListView
	DllCall("User32.dll\ScreenToClient","Ptr",HLV,"Ptr",POINT.Ptr)
	; Create a LVHITTESTINFO structure (see below)
	LVHITTESTINFO:=Buffer(24,0)
	; Store the relative mouse coordinates
	NumPut("Int",NumGet(POINT,0,"Int"),LVHITTESTINFO,0)
	NumPut("Int",NumGet(POINT,4,"Int"),LVHITTESTINFO,4)
	; Send a LVM_SUBITEMHITTEST to the ListView
	Result:=SendMessage(LVM_SUBITEMHITTEST,0,LVHITTESTINFO.Ptr,,HLV)
	; If no item was found on this position, the return value is -1
	If (Result=-1)
		Return 0
	; Get the corresponding subitem (column)
	Subitem:=NumGet(LVHITTESTINFO,16,"Int")+1
	Return Subitem
}

LVCopyCell(*)
{
	if (_List_.Item>0 and _List_.Column>0
	and _List_.Item<=_List_.GetCount() and _List_.Column<=_List_.GetCount("Column"))
	{
		Text:=_List_.GetText(_List_.Item,_List_.Column)
		A_Clipboard:=Text
		MainToolTip("Скопировано:`n" Text,,,3000,,"0xC0FFC0")
	}
	else
		MainToolTip("Ничего не выбрано",,,3000,,"0xFFA0A0")
}

LVCopyHEX(*)
{
	if (_List_.Item>0 and _List_.Column>0
	and _List_.Item<=_List_.GetCount() and _List_.Column<=_List_.GetCount("Column"))
	{
		bn:=_List_.GetText(_List_.Item,2)
		if (IsNumber(bn) and _List_.Item-bn>0 and _List_.Item-bn<=_List_.GetCount())
		{
			pack:=_List_.GetText(_List_.Item-bn,1)
			if RegExMatch(pack,"\d+",&PackN)
			{
				PackN:=PackN[PackN.Count]
				if (PackN>0 and PackN<=Device.Package.Length)
				{
					Data:=Device.Package[PackN]
					size:=Device.Package[PackN].Length
					text:=""
					loop size
						text.=Format("{:02X}",Data[A_Index]) " "
					A_Clipboard:=Text
					MainToolTip("Скопировано:`n" Text,,,3000,,"0xC0FFC0")
					Return
				}
			}
		}
		MainToolTip("Не смог скопировать",,,3000,,"0xFFA0A0")
	}
	else
		MainToolTip("Ничего не выбрано",,,3000,,"0xFFA0A0")
}

LV_ItemSelect(GuiCtrlObj, Item, Selected)
{
	global LV_Redraw
	if !LV_Redraw
	{
		LV_Redraw:=false
;		_InText_.Opt("+Redraw")
		_List_.Opt("+Redraw")
	}
	if !Selected
		return
	_List_.Item:=Item
}

LV_ContextMenu(GuiCtrlObj,Item,IsRightClick,X,Y)
{
	global LV_ByteNum
	Item:=_List_.GetNext()
	if (IsRightClick)
	{
		_List_.Column:=LV_SubitemHitTest(_List_.Hwnd)
		_List_.Item:=Item

		if (Item and _List_.Column>6)
		{
			LV_ByteNum:=_List_.GetText(Item,2)
			ListRightClick.Enable("Отрисовать график")
		}
		else
			ListRightClick.Disable("Отрисовать график")

		ListRightClick.Show()
	}
}

LVMBCopyCell(*)
{
	if (_MBMList_.Item>0 and _MBMList_.Column>0
	and _MBMList_.Item<=_MBMList_.GetCount() and _MBMList_.Column<=_MBMList_.GetCount("Column"))
	{
		Text:=_MBMList_.GetText(_MBMList_.Item,_MBMList_.Column)
		A_Clipboard:=Text
		MainToolTip("Скопировано:`n" Text,,,3000,,"0xA0FFA0")
	}
	else
		MainToolTip("Ничего не выбрано",,,3000,,"0xFFA0A0")
}

LVMB_ItemSelect(GuiCtrlObj, Item, Selected)
{
	if !Selected
		return
	_MBMList_.Item:=_MBMList_.GetNext()
	MBMRmenuSwitch()
}

LVMB_ContextMenu(GuiCtrlObj,Item,IsRightClick,X,Y)
{
	if (IsRightClick)
	{
		_MBMList_.Column:=LV_SubitemHitTest(_MBMList_.Hwnd)
		_MBMList_.Item:=_MBMList_.GetNext()
		MBMRmenuSwitch()
		MBMRmenu.Show()
	}
}

MBMRmenuSwitch()
{
	if (_MBMList_.Item and _MBMList_.GetText(_MBMList_.Item,7)!="")
	{
		for i,v in MBMRmi.OwnProps()
			MBMRmenu.Enable(v)
;		MBMRmenu.Enable("Показать график")
;		MBMRmenu.Enable("Редактировать")
;		MBMRmenu.Enable("Изменить адрес")
;		MBMRmenu.Enable("Копировать текст ячейки")
;		MBMRmenu.Enable("Удалить элемент запроса`tDel")
;		MBMRmenu.Enable("Удалить все элементы запроса кроме выбранного")
;		MBMRmenu.Enable("Удалить запрос`tShift+Del")
	}
	else
	{
		for i,v in MBMRmi.OwnProps()
			MBMRmenu.Disable(v)
;		MBMRmenu.Disable("Показать график")
;		MBMRmenu.Disable("Редактировать")
;		MBMRmenu.Disable("Изменить адрес")
;		MBMRmenu.Disable("Копировать текст ячейки")
;		MBMRmenu.Disable("Удалить элемент запроса`tDel")
;		MBMRmenu.Disable("Удалить все элементы запроса кроме выбранного")
;		MBMRmenu.Disable("Удалить запрос`tShift+Del")
	}
}

LVMB_ItemCheck(GuiCtrlObj, Item, Checked)
{
	if !Item
		return
	MBID:=0
	while(Item and !MBID)
	{
		MBID:=_MBMList_.GetText(Item,2)
		if MBID
			break
		Item--
	}
	MBID:=Number(MBID)
	if MBID
	{
		MBMap[MBID].Check:=Checked
		loop MBMap[MBID].Vals.Length
		{
			_MBMList_.Modify(Item,Checked?"+Check":"-Check")
			Item++
		}
	}
}

LVMB_DoubleClick(GuiCtrlObj, RowNum)
{
	; Column: 8 - По типу данных, 9 - HEX, 10 - BIN
	_MBMList_.Column:=LV_SubitemHitTest(_MBMList_.Hwnd)
	_MBMList_.Item:=_MBMList_.GetNext()
	MBMItem:=GetMBMItem()
	if !MBMItem[1]
		Return
	if (_MBMList_.Column<8 or _MBMList_.Column>10)
	{
		MBMModGuiShow()
		Return
	}
	MB:=GetMBMInfo(MBMItem[1])
	mtype:=MBMap[MBMItem[1]].Vals[MBMItem[2]].Type
	if (MBMModeC=MBMMode_.Slave)
	{
		if (MB.Command>4)
		{
			MainToolTip("Значение регистра для записи`n нельзя изменить в режиме `"Slave`"",,,2000,,"0xFFFFFF")
			Return
		}
		MBMGenValGui.MBMItem:=MBMItem
		loop MBMGVRG.Length
			MBMGVRG[a_index].Value:=false
		GenParams:=MBMap[MBMItem[1]].Vals[MBMItem[2]].GenParams
		if IsObject(GenParams)
		{
			if !GenParams.Mode
				GenParams.Mode:=1
			for param,val in GenParams.OwnProps()
			{
				GuiItem:=MBMGenValGui.__Item[param]
				if (GuiItem.Type="Radio")
					MBMGVRG[val].Value:=true
				else
					GuiItem.Value:=val
			}
		}
		else
			MBMGVRG[1].Value:=true
		Val:=_MBMList_.GetText(_MBMList_.Item,8)
		if IsNumber(Val)
			MBMGenValGui.__Item["NewValDEC"].Value:=Val
		else if IsObject(GenParams)
			MBMGenValGui.__Item["NewValDEC"].Value:=GenParams.NewValDEC
		MBMGenValGui.__Item["NewValDEC"].isFloat:=Slave.typemap.%mtype%="Float"
		MBMGenValGui.__Item["NewValHEX"].isFloat:=Slave.typemap.%mtype%="Float"
		MBMGenValGui.__Item["NewValBIN"].isFloat:=Slave.typemap.%mtype%="Float"
		ChangeValue(MBMGenValGui.__Item["NewValDEC"])
		MBMGenValGui.Show()
	}
	else
	{
		MBMChaValGui.MBMItem:=MBMItem
		MBMChaValGui.Column:=_MBMList_.Column
		MBMChaValGui.__Item["MBMNewValHEX"].Value:=_MBMList_.GetText(_MBMList_.Item,9)
		MBMChaValGui.__Item["MBMNewValDEC"].isFloat:=Slave.typemap.%mtype%="Float"
		MBMChaValGui.__Item["MBMNewValHEX"].isFloat:=Slave.typemap.%mtype%="Float"
		MBMChaValGui.__Item["MBMNewValBIN"].isFloat:=Slave.typemap.%mtype%="Float"
		ChangeValue(MBMChaValGui.__Item["MBMNewValHEX"])
		MBMChaValGui.show()
	}
;	MainToolTip("R=" RowNum "`nC=" _MBMList_.Column "`nI=" _MBMList_.Item "`nV=" Text,,,2000,,"0xFFFFFF")
}

MBMChaValSend(*)
{
	v:=MBMChaValGui.Submit(true)
	if (v.MBMNewValDEC="")
		Return
	MBMChaValGui.MBMNewVal:=v.MBMNewValDEC
	if (MBMModeC!=MBMMode_.Master or !MBMRun)
		SBSendData()
}

MBMGenValAcept(*)
{
	GenParams:=MBMGenValGui.Submit(true)
	Item:=MBMap[MBMGenValGui.MBMItem[1]].Vals[MBMGenValGui.MBMItem[2]]
	Item.GenParams:=GenParams.Clone()
	for param,val in Item.GenParams.OwnProps()
	{
		if IsNumber(val)
			Item.GenParams.%param%:=Number(val)
		else
			Item.GenParams.%param%:=-1
	}
	GenParams:=Item.GenParams.Clone()
	if (GenParams.Mode=1)
	{
		Item.GenParams:=""
		MB:=GetMBMInfo(MBMGenValGui.MBMItem[1])
		Ioffset:=MB.MBReg*2+Item.Start
		MBMSlave[MB.Address].Val[MB.Command,Ioffset,Item.Type]:=GenParams.NewValDEC
	}
}

DrawGraph(*)
{
	global MainGraphItem
	if (_List_.Column>6 and isNumber(LV_ByteNum))
	{
		MainGraphItem:=[LV_ByteNum+1,LVVarList[_List_.Column],""]
		StartItem:=_List_.GetNext()-LV_ByteNum
		if (StartItem<1 or StartItem>_List_.GetCount())
		{
			MainToolTip("Значение не выбрано",,,2000,,"0xFFA0A0")
			return
		}
		if (Stgs.ADDCS>=4)
		{
			GrID:=_List_.GetText(StartItem,7) " "
			GrID.=_List_.GetText(StartItem+1,7) " "
			GrID.=_List_.GetText(StartItem+2,7) " "
			GrID.=_List_.GetText(StartItem+3,3)
			MainGraphItem[3]:=GrID
		}
		else if (Stgs.ADDCS!=1)
		{
			GrID:=_List_.GetText(StartItem,7) " "
			GrID.=_List_.GetText(StartItem+1,7) " "
			GrID.=_List_.GetText(StartItem+2,7) " "
			MainGraphItem[3]:=GrID
		}
		else
		{
			GrID:=_List_.GetText(StartItem,3)
			MainGraphItem[3]:=GrID
		}
		GrID.=" b" LV_ByteNum " " LVColumns[_List_.Column]
		MainGraph.Show(,,,,GrID)
	}
	else
		MainToolTip("Значение не выбрано.",,,2000,,"0xFFA0A0")
}

UnUpdate(*)
{
	Update()
	OnRecieve(Device,-1)
}

MBMShowGraph(*)
{
	global Grafs
;	LVMBMColumns:=["Адрес","ID","Тип регистра","№ регистра","Offset",
;		 "Тип данных","Значение","Значение HEX","Значение BIN",
;		 "Актуальность","Коментарий"]
	Item:=_MBMList_.Item
	MBMItem:=GetMBMItem()
	MBMAddress:=0
	while(Item and !MBMAddress)
	{
		MBMAddress:=_MBMList_.GetText(Item,1)
		Item--
	}
	if MBMAddress
	{
		MBMAddress:=Number(MBMAddress)
		UpdateGraArr(MBMAddress)
		Grafs[MBMAddress].Show(,,,,"Адрес " MBMAddress)
		if MBMItem[2]
		{
			i:=0
			found:=false
			for MBID,MBMObj in MBMap
			{
				Addr:=MBID>>56 & 0xFF
				;MBMObj.Vals[1]:={Start:0,Type:"LV_WORD_10",Val:"",Arr:[],Comment:"",ValRaw:"",GenParams:""}
				loop MBMObj.Vals.Length
				{
					if (MBMAddress=Addr)
					{
						i++
						if (MBID=MBMItem[1] and A_Index=MBMItem[2])
						{	
							found:=true
							break
						}
					}
				}
				if found
					break
			}
			while Grafs[MBMAddress].FirstScan
				sleep 1
			if i
				Grafs[MBMAddress].Select:=i
		}
	}
}

UpdateGraArr(GraItem:=0)
{
	if GraItem
	{
		if !Grafs.Has(GraItem)
		{
			Grafs[GraItem]:=Graph()
			Grafs[GraItem].GuiGraph.Opt("+Owner" MBMGui.Hwnd)
			Grafs[GraItem].NumberOfGraf:=5
		}
		DataArray:=[]
		Names:=0
		For MBID,MBMObj in MBMap
		{
			Address:=MBID>>56 & 0xFF
			if (Address!=GraItem)
				continue
			;MBMObj.Vals:=[]
			;MBMObj.Vals[1]:={Start:0,Type:"LV_WORD_10",Val:"",Arr:[],Comment:"",ValRaw:"",GenParams:""}
			loop MBMObj.Vals.Length
			{
				oItem:=MBMObj.Vals[a_index]
				DataArray.Push(oItem.Arr)
				Names++
				Grafs[GraItem].ArrName.InsertAt(Names,oItem.Comment)
			}
		}
		Grafs[GraItem].DataArray:=DataArray.Clone()
	}
	else
	{
		PrevAddress:=0
		For MBID,MBMObj in MBMap
		{
			Address:=MBID>>56 & 0xFF
			if (Address=PrevAddress)
				continue
			PrevAddress:=Address
			if (Address and Grafs.Has(Address)) ; and !Grafs[Address].GuiHiden)
				UpdateGraArr(Address)
		}
	}
}

LVMB_LVN_KEYDOWN(oCtrl,lParam)
{
	vKey:=NumGet(lParam,A_PtrSize*3,"UShort")
	if (vKey=46 and !SchdlMBMRemove.Length) ; Delete
	{
		if GetKeyState("Shift","P")
			MBMDeleteItems()
		else
			MBMDeleteItem()
	}
}

MBMDeleteItem(*)
{
	global SchdlMBMRemove,RemovingMBM
	MBMItem:=GetMBMItem()
	if MBMItem[1]
	{
		RemovingMBM:=true
		SchdlMBMRemove.Push(MBMItem)
	}
}

MBMDeleteItemE(*)
{
	global SchdlMBMRemove,RemovingMBM
	MBMItem:=GetMBMItem()
	if MBMItem[1]
	{
		MBMItem[3]:=-2
		RemovingMBM:=true
		SchdlMBMRemove.Push(MBMItem)
	}
}

MBMDeleteItems(*)
{
	global SchdlMBMRemove,RemovingMBM
	MBMItem:=GetMBMItem()
	if MBMItem[1]
	{
		MBMItem[2]:=-1
		RemovingMBM:=true
		SchdlMBMRemove.Push(MBMItem)
	}
}

MBMDeleteAllItems(*)
{
	global SchdlMBMRemove,RemovingMBM
	MBMItem:=[-1,-2,-1]
	RemovingMBM:=true
	SchdlMBMRemove.Push(MBMItem)
}

MBMDeleteAllEmptyItems(*)
{
	global SchdlMBMRemove,RemovingMBM
	MBMItem:=[-1,-3,-1]
	RemovingMBM:=true
	SchdlMBMRemove.Push(MBMItem)
}


GetMBMItem()
{
	i:=0
	MBID:=0
	Item:=_MBMList_.Item
	if (_MBMList_.GetText(Item,5)="")
		Return [0,0,-1]
	while(Item)
	{
		i++
		MBID:=_MBMList_.GetText(Item,2)
		if MBID
			break
		Item--
	}
	if MBID
		return [Number(MBID),i,Item] ; ["MBID","MBMap[MBID].Vals[i]","Номер строки для этого MBID"]
	return [0,0,-1]
}

MBMAddItem(*)
{
	NewItem:=MBMAddGui.Submit()
	MBID:=BuildMBID(NewItem.MBM_SlaveAdressDEC
					,NewItem.MBM_Command
					,NewItem.MBM_StartRegDEC
					,NewItem.MBM_RegNumDEC)
	if !MBMap.Has(MBID)
	{
		MBMap[MBID]:={}
		MBMap[MBID].Vals:=[]
		MBMap[MBID].Act:=0
		MBMap[MBID].Check:=MBMAutoV
		AddMBMSlave(MBID)
	}
	MBReg:=MBID>>32 & 0xFFFF
	Comment:="Регистр " MBReg " с байта " NewItem.MBM_StartByte
	if (NewItem.MBM_Comment!="")
		Comment:=NewItem.MBM_Comment
	MBMap[MBID].Vals.Push({Start:NewItem.MBM_StartByte
							,Type:"LV_" NewItem.MBM_Type,Val:""
							,Arr:[[0,A_Now,A_MSec]]
							,Comment:Comment
							,ValRaw:""
							,GenParams:""})
	MBMUpdate()
}

MBMEditItem()
{
	global MBMEdit
	MBMItem:=GetMBMItem()
	if MBMItem[1]
	{
		MBMEdit:=MBMItem
		tmpEdit:=MBMap[MBMItem[1]].Vals[MBMItem[2]]
		Info:=GetMBMInfo(MBMItem[1])
		if (Info.Command>6)
			Info.Command-=8
		MBMAddGui.__Item["MBM_SlaveAdressDEC"].Value:=Info.Address
		MBMAddGui.__Item["MBM_SlaveAdressHEX"].Value:=format("{:02X}",Info.Address)
		MBMAddGui.__Item["MBM_StartRegDEC"].Value:=Info.MBReg
		MBMAddGui.__Item["MBM_StartRegHEX"].Value:=format("{:02X}",Info.MBReg)
		MBMAddGui.__Item["MBM_Command"].Value:=Info.Command
		MBMAddGui.__Item["MBM_RegNumDEC"].Value:=Info.MBNum
		MBMAddGui.__Item["MBM_RegNumHEX"].Value:=format("{:02X}",Info.MBNum)
		MBMAddGui.__Item["MBM_StartByte"].Value:=tmpEdit.Start
		MBMAddGui.__Item["MBM_Comment"].Value:=tmpEdit.Comment
		ChangeMBMAdd()
		T:=SubStr(tmpEdit.Type,4)
		Type:=1
		while(T!=MBMTypes[Type])
			Type:=a_index
		MBMAddGui.__Item["MBM_Type"].Value:=Type
	}
	ChangeMBMAdd()
}

MBMAceptItem(*)
{
	global SchdlMBMRemove,RemovingMBM
	NewItem:=MBMAddGui.Submit()
	NewMBID:=BuildMBID(	NewItem.MBM_SlaveAdressDEC
						,NewItem.MBM_Command
						,NewItem.MBM_StartRegDEC
						,NewItem.MBM_RegNumDEC)
	if !MBMap.Has(NewMBID)
	{
		MBMap[NewMBID]:={}
		MBMap[NewMBID].Vals:=[]
		MBMap[NewMBID].Act:=0
		MBMap[NewMBID].Check:=MBMAutoV
		MBMap[NewMBID].Vals.Push({Start:NewItem.MBM_StartByte
								,Type:"LV_" NewItem.MBM_Type,Val:""
								,Arr:[[0,A_Now,A_MSec]]
								,Comment:NewItem.MBM_Comment
								,ValRaw:""
								,GenParams:""})
		AddMBMSlave(NewMBID)
		RemovingMBM:=true
		SchdlMBMRemove.Push(MBMEdit)
	}
	else
	{
		if (NewMBID!=MBMEdit[1])
		{
			MBMap[NewMBID].Vals.Push({Start:NewItem.MBM_StartByte
									,Type:"LV_" NewItem.MBM_Type,Val:""
									,Arr:[[0,A_Now,A_MSec]]
									,Comment:NewItem.MBM_Comment
									,ValRaw:""
									,GenParams:""})
			RemovingMBM:=true
			SchdlMBMRemove.Push(MBMEdit)
		}
		else
		{
			if MBMap[NewMBID].Vals.Has(MBMEdit[2])
			{
				MBMoEdit:=MBMap[NewMBID].Vals[MBMEdit[2]]
				MBMoEdit.Start:=NewItem.MBM_StartByte
				MBMoEdit.Type:="LV_" NewItem.MBM_Type
				MBMoEdit.Val:=""
				MBMoEdit.ValRaw:=""
				MBMoEdit.Comment:=NewItem.MBM_Comment
			}
			else
			{
				MBMap[NewMBID].Vals.Push({Start:NewItem.MBM_StartByte
										,Type:"LV_" NewItem.MBM_Type,Val:""
										,Arr:[[0,A_Now,A_MSec]]
										,Comment:NewItem.MBM_Comment
										,ValRaw:""
										,GenParams:""})
			}
			MBMUpdate()
		}
	}
}

MBMAceptAddr(*)
{
	Critical
	global SchdlMBMRemove,RemovingMBM
	Address:=MBMModAddrGui.Submit()
	if (Address.Old=Address.New or !IsInteger(Address.New))
		Return
	Items:=[]
	For MBID in MBMap
	{
		if (Address.Old=MBID>>56 & 0xFF)
			Items.Push(MBID)
	}
	NewMBID:=0
	DoRemove:=false
	For MBID in Items
	{
		MB:=GetMBMInfo(MBID)
		NewMBID:=BuildMBID(Address.New,MB.Command,MB.MBReg,MB.MBNum)
		if !MBMap.Has(NewMBID)
		{
			MBMap[NewMBID]:=MBMap[MBID].Clone()
		}
		else
		{
			For Item in MBMap[MBID].Vals
				MBMap[NewMBID].Vals.Push(Item.Clone())
		}
		DoRemove:=true
		SchdlMBMRemove.Push([MBID,-1,0])
	}
	if (MBMSlave.Has(Address.Old))
	{
		MBMSlave[Address.New]:=MBMSlave[Address.Old].Clone()
;		MBMSlave[Address.Old]:=unset ; удалится в планировщике
	}
	else if NewMBID
		AddMBMSlave(NewMBID)
	if DoRemove
		RemovingMBM:=true
}

BuildMBID(Adress,Command,StartReg,RegCot)
{
	if (Command>6)
		Command+=8
	ByteCot:=RegCot*2
	if (Command=1 or Command=2 or Command=15)
		ByteCot:=ceil(RegCot/8)
	if (Command=5 or Command=6)
		ByteCot:=2
	MBNum:=(Command!=5 and Command!=6)?RegCot:1
	return Adress<<56 | Command<<48 | StartReg<<32 | MBNum<<16 | ByteCot
}

AddMBMSlave(MBID)
{
	Address:=MBID>>56 & 0xFF
	if (Address and !MBMSlave.Has(Address))
		MBMSlave[Address]:=Slave()
}

SpinProgress()
{
	static Progres:=0
	Progress.Value:=Progres
	Progres++
	if (Progres>100)
		Progres:=100
}

SaveFile(*)
{
	OldSaveFileName:=COMPort " " a_DD "." a_MM "." a_YYYY " " a_hour "." a_min
	Thread "NoTimers"
	SaveFileName:=FileSelect("S16",OldSaveFileName,"Сохранить данные буфера приема","COM terminal buffer data (*.ctbd)")
	Thread "NoTimers",false

	if (SaveFileName="")
	{
		MainToolTip("Отменено",,,2000,,"0xFFFFFF")
		return
	}
	SaveFileName:=instr(SaveFileName,".ctbd")?SaveFileName:SaveFileName . ".ctbd"
	MainToolTip("Сохранение файла",,,2000,,"0xA0FFA0")
	_text_.Text:="`nСохранение файла...`n"
	SetMBMStatusBar()
	sleep 200

	Progress.Value:=0
	SetTimer SpinProgress,100
	SaveBuffer:={}
	SaveBuffer.Package:=Device.Package.Clone()
	SaveBuffer.TimeStamp:=Device.TimeStamp.Clone()
	SaveBuffer.AddCS:=Stgs.AddCS
	SaveBuffer.E_Baud:=E_Baud.Value
	SaveBuffer.E_Parity:=E_Parity.Value
	SaveBuffer.E_ByteSize:=E_ByteSize.Value
	SaveBuffer.E_StopBits:=E_StopBits.Value
	SaveBuffer.E_ReadIT:=E_ReadIT.Value
	S:=ObjDump(SaveFileName,SaveBuffer)
	SetTimer SpinProgress,0
	Progress.Value:=0
	if !S
	{
		MsgBox "Не возможно создать файл " SaveFileName "."
		return
	}
	MainToolTip("Файл сохранен.",,,2000,,"0xA0FFA0")
	_text_.Text:="`n`nФайл сохранен."
	SetMBMStatusBar()
;	Msgbox,Сохранено.
}

OpenFile(*)
{
	static OldOpenFileName:=""
	OpenFileName:=FileSelect(3,OldOpenFileName,"Открыть сохраненные данные буфера приема","COM terminal buffer data (*.ctbd)")

	if (OpenFileName="")
	{
		MainToolTip("Отменено",,,2000,,"0xFFA0A0")
		return
	}
	OldOpenFileName:=OpenFileName

	MainToolTip("Файл загружается",,,2000,,"0xA0FFA0")
	_text_.Text:="Файл загружается"
	SetMBMStatusBar()
	Progress.Value:=0
	SetTimer SpinProgress,100
	SaveBuffer:=ObjLoad(OpenFileName)
	SetTimer SpinProgress,0
	Progress.Value:=0

	if !isObject(SaveBuffer)
	{
		SaveBuffer:=unset
		_text_.Text:="`n`nНевозможно открыть файл"
		SetMBMStatusBar()
		MsgBox "Невозможно открыть файл " OpenFileName "."
		return
	}
	if (SaveBuffer.HasOwnProp("Package") and SaveBuffer.HasOwnProp("TimeStamp") and SaveBuffer.HasOwnProp("AddCS")
	and SaveBuffer.HasOwnProp("E_Baud") and SaveBuffer.HasOwnProp("E_Parity")
	and SaveBuffer.HasOwnProp("E_ByteSize") and SaveBuffer.HasOwnProp("E_StopBits")
	and SaveBuffer.HasOwnProp("E_ReadIT"))
	{
		SBDisconnectCOM()
		settimer AceptSettings,0
		settimer ComList,0
		settimer ConnectFix,0
		loop 10
			sleep 100
		Device.Package:=SaveBuffer.Package.Clone()
		Device.TimeStamp:=SaveBuffer.TimeStamp.Clone()
		global Stgs
		SubmitAll()
		Stgs.AddCS:=SaveBuffer.AddCS
		MainGui.__Item["AddCS"].Value:=Stgs.AddCS
		E_Baud.Value:=SaveBuffer.E_Baud
		E_Parity.Value:=SaveBuffer.E_Parity
		E_ByteSize.Value:=SaveBuffer.E_ByteSize
		E_StopBits.Value:=SaveBuffer.E_StopBits
		E_ReadIT.Value:=SaveBuffer.E_ReadIT
		AddCSSelect()
		MainToolTip("Файл открыт",,,2000,,"0xA0FFA0")
		_text_.Text:="`n`tФайл открыт"
		SetMBMStatusBar()
		UnUpdate()
	}
	else
	{
		_text_.Text:="`tФайл открыт`nно не содержит данных"
		MsgBox "Файл " OpenFileName " не содержит нужных данных."
		return
	}
}

MBMSaveFile(ItemName,ItemPos,MyMenu)
{
	OldSaveFileName:=COMPort " " a_DD "." a_MM "." a_YYYY " " a_hour "." a_min
	Thread "NoTimers"
	SaveFileName:=FileSelect("S16",OldSaveFileName,"Сохранить карту регистров","Modbus registers map file (*.mrmf)")
	Thread "NoTimers",false
	if (SaveFileName="")
	{
		MainToolTip("Отменено",,,2000,,"0xFFA0A0")
		return
	}
	SaveFileName:=instr(SaveFileName,".mrmf")?SaveFileName:SaveFileName . ".mrmf"
	MainToolTip("Сохранение файла",,,2000,,"0xA0FFA0")
	_text_.Text:="`nСохранение файла...`n"
	SetMBMStatusBar()

	Progress.Value:=0
	SetTimer SpinProgress,100
	SaveBuffer:={}
	SaveBuffer.MBMap:=MBMap.Clone()
	SaveBuffer.AddCS:=Stgs.AddCS
	SaveBuffer.E_Baud:=E_Baud.Value
	SaveBuffer.E_Parity:=E_Parity.Value
	SaveBuffer.E_ByteSize:=E_ByteSize.Value
	SaveBuffer.E_StopBits:=E_StopBits.Value
	SaveBuffer.E_ReadIT:=E_ReadIT.Value
	if (ItemName="Сохранить без истории значений...")
	{
		For MBID,MBMObj in SaveBuffer.MBMap
		{
			loop MBMObj.Vals.Length
				MBMObj.Vals[a_index].Arr:=[[0,A_Now,A_MSec]]
		}
	}
	S:=ObjDump(SaveFileName,SaveBuffer)
	SetTimer SpinProgress,0
	Progress.Value:=0
	if !S
	{
		MsgBox "Не возможно создать файл " SaveFileName "."
		return
	}
	MainToolTip("Файл сохранен.",,,2000,,"0xA0FFA0")
	_text_.Text:="`n`nФайл сохранен."
	SetMBMStatusBar()
}

MBMOpenMap(*)
{
	if MBMOpenFile()
		MBMGuiShow()
}
MBMOpenFile(*)
{
	static OldOpenFileName:=""
	OpenFileName:=FileSelect(3,OldOpenFileName,"Открыть сохраненную карту регистров","Modbus registers map file (*.mrmf)")

	if (OpenFileName="")
	{
		MainToolTip("Отменено",,,2000,,"0xFFFFFF")
		return
	}
	OldOpenFileName:=OpenFileName

	MainToolTip("Файл загружается",,,2000,,"0xA0FFA0")
	_text_.Text:="Файл загружается"
	SetMBMStatusBar()
	Progress.Value:=0
	SetTimer SpinProgress,100
	SaveBuffer:=ObjLoad(OpenFileName)
	SetTimer SpinProgress,0
	Progress.Value:=0

	if !isObject(SaveBuffer)
	{
		SaveBuffer:=unset
		MsgBox "Невозможно открыть файл " OpenFileName "."
		_text_.Text:="`n`nНевозможно открыть файл"
		SetMBMStatusBar()
		return
	}
	if (SaveBuffer.HasOwnProp("MBMap") and SaveBuffer.HasOwnProp("AddCS")
	and SaveBuffer.HasOwnProp("E_Baud") and SaveBuffer.HasOwnProp("E_Parity")
	and SaveBuffer.HasOwnProp("E_ByteSize") and SaveBuffer.HasOwnProp("E_StopBits")
	and SaveBuffer.HasOwnProp("E_ReadIT"))
	{
		SBDisconnectCOM()
		settimer AceptSettings,0
		settimer ComList,0
		settimer ConnectFix,0
		loop 10
			sleep 100
		global MBMap, Stgs
		SubmitAll()
		MBMap:=SaveBuffer.MBMap.Clone()
		Stgs.AddCS:=SaveBuffer.AddCS
		MainGui.__Item["AddCS"].Value:=Stgs.AddCS
		E_Baud.Value:=SaveBuffer.E_Baud
		E_Parity.Value:=SaveBuffer.E_Parity
		E_ByteSize.Value:=SaveBuffer.E_ByteSize
		E_StopBits.Value:=SaveBuffer.E_StopBits
		E_ReadIT.Value:=SaveBuffer.E_ReadIT
		AddCSSelect()
		for MBID,MBMObj in MBMap
		{
			AddMBMSlave(MBID)
		}
		MainToolTip("Файл открыт",,,2000,,"0xA0FFA0")
		_text_.Text:="`n`tФайл открыт"
		SetMBMStatusBar()
		MBMUpdate()
		return true
	}
	else
	{
		MsgBox "Файл " OpenFileName " не содержит нужных данных."
		return
	}
}

SWMBMMode(ItemName, ItemPos, MyMenu)
{
	global MBMModeC
	MBMMode.Uncheck("Сканирование")
	MBMMode.Uncheck("Мастер")
	MBMMode.Uncheck("Слейв")
	MBMMode.Check(ItemName)
	if MBMRun
		MBMConnection.Enable("Стоп")
	else
		MBMConnection.Enable("Пуск")
	if (ItemName="Сканирование")
	{
		MBMStop()
		MBMConnection.Disable("Пуск")
		MBMConnection.Disable("Стоп")
		MBMModeC:=MBMMode_.Scan
	}
	else if (ItemName="Мастер")
		MBMModeC:=MBMMode_.Master
	else if (ItemName="Слейв")
		MBMModeC:=MBMMode_.Slave
	SetMBMStatusBar()
}

SWMBMAutoV(*)
{
	global MBMAutoV
	MBMAutoV:=!MBMAutoV
	if MBMAutoV
		MBMMode.Check("Ставить галочки при добавлении новых запросов")
	else
		MBMMode.Uncheck("Ставить галочки при добавлении новых запросов")
}

MBMUncheckAll(*)
{
	For MBID,MBMObj in MBMap
		MBMap[MBID].Check:=false
	MBMUpdate()
}

MBMCheckAll(*)
{
	For MBID,MBMObj in MBMap
		MBMap[MBID].Check:=true
	MBMUpdate()
}

MBMStart(*)
{
	global MBMRun,MBMNext
	MBMRun:=true
	MBMNext:=1
	SetTimer(MBMTimeOut,-MBMTime_Out)
	MBMConnection.Disable("Пуск")
	MBMConnection.Enable("Стоп")
	SetMBMStatusBar()
}

MBMStop(*)
{
	global MBMRun
	MBMRun:=false
	MBMConnection.Enable("Пуск")
	MBMConnection.Disable("Стоп")
	SetMBMStatusBar()
}

SetMBMStatusBar()
{
	if (MBMModeC=MBMMode_.Scan)
		Mode:="Сканирование"
	else if (MBMModeC=MBMMode_.Master)
		Mode:="Мастер"
	else if (MBMModeC=MBMMode_.Slave)
		Mode:="Слейв"

	text:="Режим: " Mode
	text.=Mode!="Сканирование" ? "  |  Состояние: " (MBMRun ? "работает" : "остановлен") : ""
	tmp1:=RegExReplace(_text_.Text,"m)[`t ][`t ]+","")
	tmp1:=RegExReplace(tmp1,"m)Отключиться","")
	text.="`t" RegExReplace(tmp1,"m)`n","  ")

	StMBMBar.SetText(text)
}

MBMTimeOut()
{
	global MBMNext
	MBMNext:=-2
	if MBMap.Has(MBMSendID)
		MBMap[MBMSendID].Act:=MBMNext
}

FormReqest(MBID,i:=unset,Val:=unset,Column:=unset)
{
	MB:=GetMBMInfo(MBID)
	;MBMObj.Vals[i]:={Start:0,Type:"LV_WORD_10",Val:"",Arr:[],Comment:"",ValRaw:"",GenParams:""}
	Start:=MBMap[MBID].Vals[i].Start
	mtype:=MBMap[MBID].Vals[i].Type
	size:=typesize.%mtype%
	isLV_DEC:=(size=1)

	OldVal:=0
	if isLV_DEC
	{
		loop MBMap[MBID].Vals.Length
		{
			Item:=MBMap[MBID].Vals[a_index]
			IType:=Item.Type
			ISize:=typesize.%IType%
			order:=typeorder.%IType%
			ISS:=Item.Start+ISize
			if (ISize=1 or Item.Start&1 or Item.Start>Start or Start>=ISS)
				Continue
			buf:=DECToDATA(Item.ValRaw,false,Slave.typemapRaw.%IType%,ISize)
			dS:=Start-Item.Start
			if (dS&1)
				dS--
			if (ISize=4)
			{
				if (dS=0)
					dS:=2
				else
					dS:=0
			}
			OldVal:=NumGet(buf,dS,"UShort")
			if (Start&1)
			{
				OldVal&=0xff00
				OldVal>>=8
			}
			else
				OldVal&=0x00ff
			Break
		}
	}
	; Column: 8 - По типу данных, 9 - HEX, 10 - BIN
	if (Column=8) ; По типу данных
		buf:=DECToDATA(Number(Val),false,Slave.typemap.%mtype%,size)
	else if (Column=9) ; HEX
		buf:=HEXstrToDATA(Val)
	else if (Column=10) ; BIN
		buf:=BINstrToDATA(Val,true)
	if isLV_DEC
		size:=2
	buf.Size:=size
	order:=typeorder.%mtype%
	if (order="0")
	{
		NumPut("UChar",OldVal,buf,1)
		if (Start&1)
			order:="10"
		else
			order:="01"
	}
	tmp:=Buffer(8,0)
	loop Parse order
		NumPut("UChar",NumGet(buf,A_Index-1,"UChar"),tmp,A_LoopField)
	ValHEX:=DATAtoHEX(tmp,0,Size)

	Resp:=Format("{:02X}",MB.Address)
	if (size=4) ; Здесь нехвтает coil регистров
		Resp.="10"
	else
		Resp.="06"
	if (Start&1)
		Start-=1
	Resp.=Format("{:04X}",MB.MBReg+Start//2)
	if (size=4)
		Resp.="000204"
	Resp.=ValHEX
	Return Resp
}

SyncSlaveRegs(MBID,Data)
{
	MB:=GetMBMInfo(MBID)
	if (MB.Command<=4)
		Return
	Start:=5
	if (MB.Command=15 or MB.Command=16)
		Start:=8
	if (Data.Length<=Start+2)
		Return
	lData:=Data.Clone()
	lData.RemoveAt(1,Start-1)
	lData.RemoveAt(lData.Length-1,2)

	offset:=MB.MBReg*2
	MBMSlave[MB.Address].Vals[offset]:=lData

	For ID,MBMObj in MBMap
	{
		CurMB:=GetMBMInfo(ID)
		if (CurMB.Command!=3)
			Continue
		if (ID=MBID or MB.Address!=CurMB.Address 
		or MB.MBReg+MB.MBNum<CurMB.MBReg or MB.MBReg>CurMB.MBReg+CurMB.MBNum)
			Continue
		;MBMObj.Vals[1]:={Start:0,Type:"LV_WORD_10",Val:"",Arr:[],Comment:"",ValRaw:"",GenParams:""}
		loop MBMObj.Vals.Length
		{
			Item:=MBMObj.Vals[a_index]
			Ioffset:=CurMB.MBReg*2+Item.Start
			Item.Val:=MBMSlave[MB.Address].Val[CurMB.Command,Ioffset,Item.Type]
			Item.ValRaw:=MBMSlave[MB.Address].ValRaw
;			if (CurMB.Command=2 or CurMB.Command=4) ; Здесь не хватает coil регистров
;			{
;				Item.Val:=MBMSlave[MB.Address].ValI[Ioffset,Item.Type]
;				Item.ValRaw:=MBMSlave[MB.Address].ValIRaw
;			}
;			else
;			{
;				Item.Val:=MBMSlave[MB.Address].ValH[Ioffset,Item.Type]
;				Item.ValRaw:=MBMSlave[MB.Address].ValHRaw
;			}
		}
	}
}

GetMBMInfo(MBID)
{
	Address:=MBID>>56 & 0xFF
	Command:=MBID>>48 & 0xFF
	MBReg:=MBID>>32 & 0xFFFF
	MBNum:=MBID>>16 & 0xFFFF
	ByteCot:=MBNum*2
	if (Command=1 or Command=2 or Command=15)
		ByteCot:=ceil(MBNum/8)
	if (Command=5 or Command=6)
		ByteCot:=2
	Return {Address:Address,Command:Command,MBReg:MBReg,MBNum:MBNum,ByteCot:ByteCot}
}

class Slave
{
;	static typesize:={LV_DEC:1,LV_WORD_10:2,LV_WORD_01:2,LV_INT_10:2,LV_INT_01:2,
;					LV_DWORD_3210:4,LV_DWORD_1032:4,LV_DWORD_2301:4,LV_DWORD_0123:4,
;					LV_DINT_3210:4,LV_DINT_1032:4,LV_DINT_2301:4,LV_DINT_0123:4,
;					LV_Float_3210:4,LV_Float_1032:4,LV_Float_2301:4,LV_Float_0123:4}
	static typemap:={LV_DEC:"UChar",LV_WORD_10:"UShort",LV_WORD_01:"UShort",LV_INT_10:"Short",LV_INT_01:"Short",
					LV_DWORD_3210:"UInt",LV_DWORD_1032:"UInt",LV_DWORD_2301:"UInt",LV_DWORD_0123:"UInt",
					LV_DINT_3210:"Int",LV_DINT_1032:"Int",LV_DINT_2301:"Int",LV_DINT_0123:"Int",
					LV_Float_3210:"Float",LV_Float_1032:"Float",LV_Float_2301:"Float",LV_Float_0123:"Float"}
	static typemapRaw:={LV_DEC:"UChar",LV_WORD_10:"UShort",LV_WORD_01:"UShort",LV_INT_10:"UShort",LV_INT_01:"UShort",
					LV_DWORD_3210:"UInt",LV_DWORD_1032:"UInt",LV_DWORD_2301:"UInt",LV_DWORD_0123:"UInt",
					LV_DINT_3210:"UInt",LV_DINT_1032:"UInt",LV_DINT_2301:"UInt",LV_DINT_0123:"UInt",
					LV_Float_3210:"UInt",LV_Float_1032:"UInt",LV_Float_2301:"UInt",LV_Float_0123:"UInt"}

	__New(size:=0xFFFF<<1)
	{
		this.Holding:=Buffer(size,0)
		this.Input:=Buffer(size,0)
		this.ValRaw:=0
		this.ST:=A_TickCount
		this.Gens:=Map()
	}

	ValH[offset,mtype:="LV_DEC"]
	{
		Get
		{
			tmp:=Buffer(8,0)
			order:=typeorder.%mtype%
			loop Parse order
				NumPut("UChar",NumGet(this.Holding,offset+A_Index-1,"UChar"),tmp,A_LoopField)
			this.ValRaw:=NumGet(tmp,0,Slave.typemapRaw.%mtype%)
			Return NumGet(tmp,0,Slave.typemap.%mtype%)
		}
		Set
		{
			tmp:=Buffer(8,0)
			NumPut(Slave.typemap.%mtype%,Value,tmp,0)
			order:=typeorder.%mtype%
			loop Parse order
				NumPut("UChar",NumGet(tmp,A_LoopField,"UChar"),this.Holding,offset+A_Index-1)
			Return NumGet(tmp,0,Slave.typemap.%mtype%)
		}
	}
	ValI[offset,mtype:="LV_DEC"]
	{
		Get
		{
			tmp:=Buffer(8,0)
			order:=typeorder.%mtype%
			loop Parse order
				NumPut("UChar",NumGet(this.Input,offset+A_Index-1,"UChar"),tmp,A_LoopField)
			this.ValRaw:=NumGet(tmp,0,Slave.typemapRaw.%mtype%)
			Return NumGet(tmp,0,Slave.typemap.%mtype%)
		}
		Set
		{
			tmp:=Buffer(8,0)
			NumPut(Slave.typemap.%mtype%,Value,tmp,0)
			order:=typeorder.%mtype%
			loop Parse order
				NumPut("UChar",NumGet(tmp,A_LoopField,"UChar"),this.Input,offset+A_Index-1)
			Return NumGet(tmp,0,Slave.typemap.%mtype%)
		}
	}

	Val[Command:=3,Ioffset:=0,mtype:="LV_DEC"]
	{
		Get
		{
			if (Command=2 or Command=4) ; Здесь не хватает coil регистров
				return this.ValI[Ioffset,mtype]
			else
				return this.ValH[Ioffset,mtype]
		}
		Set
		{
			if (Command=2 or Command=4) ; Здесь не хватает coil регистров
				return this.ValI[Ioffset,mtype]:=Value
			else
				return this.ValH[Ioffset,mtype]:=Value
		}
	}

	Vals[offset]
	{
		Set
		{
			loop Value.length
				NumPut("UChar",Value[A_Index],this.Holding,offset+A_Index-1)
		}
	}

	FormResponse(MBID)
	{
		this.UpdateGens(MBID)
		MB:=GetMBMInfo(MBID)
		offset:=MB.MBReg*2
		Resp:=Format("{:02X}",MB.Address) Format("{:02X}",MB.Command)
		if (MB.Command<=4)
		{
			if (MB.Command=1 or MB.Command=3)
				Registr:="Holding"
			else
				Registr:="Input"
			Resp.=Format("{:02X}",MB.ByteCot & 0xFF)
			loop MB.ByteCot
				Resp.=Format("{:02X}",NumGet(this.%Registr%,offset+A_Index-1,"UChar"))
		}
		else if (MB.Command=5) ; coil регистр
		{
			Resp.=Format("{:04X}",MB.MBReg)
			offset:=MB.MBReg//16
			if (NumGet(this.Holding,offset,"UShort")&Mod(MB.MBReg,16))
				Resp.="FF00"
			else
				Resp.="0000"
		}
		else if (MB.Command=6)
		{
			Resp.=Format("{:04X}",MB.MBReg)
			loop 2
				Resp.=Format("{:02X}",NumGet(this.Holding,offset+A_Index-1,"UChar"))
		}
		else
		{
			Resp.=Format("{:04X}",MB.MBReg)
			Resp.=Format("{:04X}",MB.MBNum)
		}
		Return Resp
	}

	RemoveGen(MBID,I)
	{
		if (this.Gens.Has(MBID) and this.Gens[MBID].Has(I))
			this.Gens[MBID].Delete(I)
	}

	UpdateGens(MBID)
	{
		found:=0
		for aMBID,MBMObj in MBMap
		{
			if (aMBID=MBID)
				Continue
;			MBID:=_Addres<<56 | _Command<<48 | MBReg<<32 | MBNum<<16 | ByteCot
			tmp1:= MBID&(0xFF<<56|0xFF<<32)
			tmp2:=aMBID&(0xFF<<56|0xFF<<32)
			if (tmp1=tmp2)
			{
				found:=aMBID
				Break
			}
		}
		OneMoreGen:
		MB:=GetMBMInfo(MBID)
		Loop MBMap[MBID].Vals.Length
		{
			I:=A_Index
			Item:=MBMap[MBID].Vals[I]
			Ioffset:=MB.MBReg*2+Item.Start
			Gen:=Item.GenParams
			if (!IsObject(Gen) or Gen.Mode=0)
			{
				this.RemoveGen(MBID,I)
				Continue
			}
			if (Gen.Mode=1)
			{
;				this.Val[MB.Command,Ioffset,Item.Type]:=Gen.NewValDEC Уже присваивается в MBMGenValAcept()
				Gen.Mode:=0
				this.RemoveGen(MBID,I)
				Continue
			}
			if (Gen.Mode=2)
			{
				this.Val[MB.Command,Ioffset,Item.Type]:=Gen.NewValDEC
				Continue
			}
			if !this.Gens.Has(MBID)
				this.Gens[MBID]:=Map()
			if (!this.Gens[MBID].Has(I) or this.Gens[MBID][I]="")
				this.Gens[MBID][I]:={ST:A_TickCount,Per:1,Amp:1,Duty:0.5,SinOnce:false}
			Gens:=this.Gens[MBID][I]
			Amount:=A_TickCount-Gens.ST
			if (Amount>=Gens.Per)
			{
				Amount-=Gens.Per*(Amount//Gens.Per)
				Gens.Amp:=Random(Gen.AmpMin,Gen.AmpMax)
				if (Gen.PeriodMin!=Gen.PeriodMax or Gens.Per!=Gen.PeriodMax)
				{
					Gens.Per:=Round(Random(Gen.PeriodMin*1000,Gen.PeriodMax*1000))
					if (Amount>Gens.Per)
					{
						Amount:=0
						Gens.ST:=A_TickCount
					}
					else
						Gens.ST:=A_TickCount-Amount
				}
				Gens.Duty:=Random(Gen.DutyMin/100,Gen.DutyMax/100)
				if (Gens.Duty=0)
					Gens.Duty:=0.0000001
				else if (Gens.Duty=1)
					Gens.Duty:=0.9999999
			}
			phase:=Amount/Gens.Per
			if (Gen.GenType=1) ;синус
			{
				if (phase<Gens.Duty)
				{
					if !Gens.SinOnce
						Gens.Amp:=Random(Gen.AmpMin,Gen.AmpMax)
					Gens.SinOnce:=true
					Val:=Sin(phase/Gens.Duty*Pi)
				}
				else
				{
					if Gens.SinOnce
						Gens.Amp:=Random(Gen.AmpMin,Gen.AmpMax)
					Gens.SinOnce:=false
					Val:=-Sin((phase-Gens.Duty)/(1-Gens.Duty)*Pi)
				}
;				Val:=Sin(phase*2*Pi)
			}
			else if (Gen.GenType=2) ;меандр
			{
				Val:=phase<Gens.Duty?1:0
			}
			else if (Gen.GenType=3) ;треугольник
			{
				if (phase<Gens.Duty)
					Val:=phase/Gens.Duty
				else
					Val:=(1-phase)/(1-Gens.Duty)
;				Val:=4*phase+0.75-0.5)-1
			}
			this.Val[MB.Command,Ioffset,Item.Type]:=Val*Gens.Amp+Gen.Offset+Random(-Gen.Noise,Gen.Noise)
		}
		if found
		{
			MBID:=found
			found:=0
			Goto OneMoreGen
		}
	}
}


