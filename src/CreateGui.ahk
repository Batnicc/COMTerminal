
CreateVars()
{
	global
	
	FontSize:=8
	Pi:=3.141592653589
	LVS_EX_DOUBLEBUFFER:="LV0x10000"
	LVS_EX_HEADERDRAGDROP:="LV0x10"
	Rownums:=100000
	E_Text_h:=510
	hGroupBuffer_h:=E_Text_h+101
	E_Gr_Snd_h:=E_Text_h-57
	E_1_ShiftSize:=170
	E_1_h:=E_1_ShiftSize+25
	E_RTU_Val_y:=E_1_h-E_1_ShiftSize+5
	CreateGui_w:=960
	CreateGui_h:=E_Text_h+140
	ShiftSpaceX:=500
	ShiftSpaceY:=950

	ICON_CRC_ERROR:=132
	ICON_EMPTY:=0
	ICON_ERROR:=78
	ICON_INFO:=222
	ICON_REGISTER:=13 ;268
	ICON_START:=138
	ICON_STOP:=113
	ICON_V:=145
	ICON_X:=272

	ICON_CLEAN:=50
	ICON_OPEN:=4
	ICON_CLOSE:=132
	ICON_SAVE:=259
	ICON_EXIT:=28
	ICON_CLEAR:=146
	ICON_BACK:=147
	ICON_FILTER:=56
	ICON_SEARCH:=23
	ICON_SKIP:=25
	ICON_ANALYZE:=69
	ICON_HIDE_PCKGS:=66
	ICON_HELP:=211
	ICON_ABOUT:=222
	ICON_SHOW:=255
	ICON_HIDE:=256
	ICON_FAVORITE:=209
	ICON_MANUAL:=29
	ICON_RESET:=239
	ICON_SMOOTH:=131
	ICON_STOP_SCROLL:=175
	ICON_SIZE:=23
	ICON_GRAFDRAW:=217
	ICON_NEW:=55
	ICON_DELETE_E:=235

	(RTU_Command_List:=[]).Length:=8
	RTU_Command_List[1]:="Read Coil Status (Чтение DO) 01"
	RTU_Command_List[2]:="Read Input Status (Чтение DI) 02"
	RTU_Command_List[3]:="Read Holding Reg. (Чтение AO) 03"
	RTU_Command_List[4]:="Read Input Register (Чтение AI) 04"
	RTU_Command_List[5]:="Force Single Coil (Запись DO) 05"
	RTU_Command_List[6]:="Preset Single Reg. (Запись AO) 06"
	RTU_Command_List[7]:="Force Mult. Coils (Запись неск. DO) 0f"
	RTU_Command_List[8]:="Force Mult. Reg. (Запись неск. AO) 10"

	(RTUF:=[]).Length:=16
	RTUF[1]:="DO"
	RTUF[2]:="DI"
	RTUF[3]:="AO"
	RTUF[4]:="AI"
	RTUF[5]:="1 DO"
	RTUF[6]:="1 AO"
	RTUF[15]:="# DO"
	RTUF[16]:="# AO"

	(RTUErr:=[]).Length:=11
	RTUErr[1]:="У слейва нет такой команды."
	RTUErr[2]:="Регистр недоступен."
	RTUErr[3]:="Недопустимая величина значения."
	RTUErr[4]:="Ошибка во время выполнения действия."
	RTUErr[5]:="Обрабатываю запрос, ждите..."
	RTUErr[6]:="Обрабатываю команду, ждите..."
	RTUErr[7]:="Не могу выполнить программную функцию. Запросите диагностические данные."
	RTUErr[8]:="Ошибка паритета. Повторите запрос или обратитесь в сервис."
	RTUErr[10]:="Шлюз не правильно настроен или перегружен."
	RTUErr[11]:="Слейв устройства нет в сети или от него нет ответа."

	ImageListID:=IL_Create(300)
	loop 300
		IL_Add(ImageListID,"shell32.dll",a_index)

	FileOpened:=false
	COMPort:=""
	Attempt:=true
	InWork:=0
	StopProc:=false
	LastFormat:="HEX"
	PrevDTSValue:=""
	PrevDTSValueF:=""
	PrevSDTSValue:=""
	PrevSDTSValueF:=""
	ChoiceType:="UChar"
	ChoiceSize:=1
	CodePage:=1251
	FloatFormat:=6
	LV_Redraw:=true
	RepeatSend:=false
	SearchAddress:=0
	ScanRegs:=0
	FirstFound:=0
	MBMap:=Map()
	MBMSlave:=Map()
	ParsingRun:=false
	MBMListUpdate:=false
	Grafs:=Map()
	SchdlMBMRemove:=[]
	RemovingMBM:=false
	MBMEdit:={}
	DeviceDiskonnect:=false
	MBMModeC:=1
	MBMMode_:={Scan:1,Master:2,Slave:3}
	MBMRun:=false
	MBMNext:=1
	MBMSendID:=0
	MBMTime_Out:=1500
	MBMAutoV:=true
}

CreateMenus()
{
	global
	ListRightClick:=Menu()
	ListRightClick.Add("Очистить",Update)
	ListRightClick.Add("Вернуть пакеты",ReturnPackGuiShow)
	ListRightClick.Add()
	ListRightClick.Add("Очистить безвозвратно",ClearBuf)
	ListRightClick.Add()
	ListRightClick.Add("Фильтровать данные",FiltGuiShow)
;	ListRightClick.Add("Найти в таблице...",test)
	ListRightClick.Add("Копировать текст ячейки",LVCopyCell)
	ListRightClick.Add("Копировать пакет как HEX строку",LVCopyHEX)
	ListRightClick.Add("Отрисовать график",DrawGraph)
	ListRightClick.Disable("Отрисовать график")
	ListRightClick.SetIcon("Очистить","shell32.dll",ICON_CLEAR)
	ListRightClick.SetIcon("Вернуть пакеты","shell32.dll",ICON_BACK)
	ListRightClick.SetIcon("Очистить безвозвратно","shell32.dll",ICON_X)
	ListRightClick.SetIcon("Фильтровать данные","shell32.dll",ICON_FILTER)
;	ListRightClick.SetIcon("Найти в таблице...","shell32.dll",ICON_SEARCH)
	ListRightClick.SetIcon("Отрисовать график","shell32.dll",ICON_GRAFDRAW)

	FileMenu:=Menu()
	FileMenu.Add("Открыть...",OpenFile)
	FileMenu.Add("Сохранить...",SaveFile)
	FileMenu.Add()
	FileMenu.Add("Открыть карту регистров Modbus...",MBMOpenMap)
	FileMenu.Add()
	FileMenu.Add("Количество знаков после запятой...",SetFF)
	FileMenu.Add("Кодовая страница...",SetCP)
	FileMenu.Add()
	FileMenu.Add("Выход",Exit)
	FileMenu.SetIcon("Открыть...","shell32.dll",ICON_OPEN)
	FileMenu.SetIcon("Сохранить...","shell32.dll",ICON_SAVE)
	FileMenu.SetIcon("Открыть карту регистров Modbus...","shell32.dll",ICON_OPEN)
	FileMenu.SetIcon("Выход","shell32.dll",ICON_EXIT)

	BufferMenu:=Menu()
	BufferMenu.Add("Очистить",Update)
	BufferMenu.Add("Вернуть пакеты",ReturnPackGuiShow)
	BufferMenu.Add()
	BufferMenu.Add("Очистить безвозвратно",ClearBuf)
	BufferMenu.Add("Фильтровать данные",FiltGuiShow)
;	BufferMenu.Add("Найти в таблице...",test)
	BufferMenu.Add()
	BufferMenu.Add("Открыть график",(*)=>MainGraph.Show())
	BufferMenu.SetIcon("Очистить","shell32.dll",ICON_CLEAR)
	BufferMenu.SetIcon("Вернуть пакеты","shell32.dll",ICON_BACK)
	BufferMenu.SetIcon("Очистить безвозвратно","shell32.dll",ICON_X)
	BufferMenu.SetIcon("Фильтровать данные","shell32.dll",ICON_FILTER)
;	BufferMenu.SetIcon("Найти в таблице...","shell32.dll",ICON_SEARCH)
	BufferMenu.SetIcon("Открыть график","shell32.dll",ICON_GRAFDRAW)

	HelpMenu:=Menu()
	HelpMenu.Add("Помощь",HelpGuiShow)
	HelpMenu.Add("О программе",AboutGuiShow)
	HelpMenu.SetIcon("О программе","shell32.dll",ICON_ABOUT)

	MainMenu:=MenuBar()
	MainMenu.Add("Файл",FileMenu)
	MainMenu.Add("Буфер приема",BufferMenu)
;	MainMenu.Add("График",GrafMenu)
	MainMenu.Add("Справка",HelpMenu)
}

CreateMainGui()
{
	global
	MainGui:=Gui("+Resize")
	MainGui.Title:="COM Terminal v" Version
	MainGui.OnEvent("Close",Exit)
	MainGui.OnEvent("Escape",Exit)
	MainGui.OnEvent("Size",MainGui_Size)
	MainGui.Menubar:=MainMenu
	MainGui.MarginX:=10
	MainGui.MarginY:=10
	MainGui.SetFont("s" FontSize,"Tahoma")
	MainGui.SubFunc:="SubmitAll"
	StBar:=MainGui.AddStatusBar()
	StBar.SetText("Не подключен")

	; Настройки COM-порта ;
	MainGui.AddGroupBox("xm ym w210 h145","Настройки COM-порта")
	E_COMUSB:=MainGui.AddRadio("Checked xp+10 yp+20 w130","USB-COM устройство")
	E_COMNom:=MainGui.AddRadio("xp y+10 w106 Section","COM-порт №")
	(E_COMNum:=MainGui.AddEdit("x+10 yp-3 w50 Number Limit3")).OnEvent("Change",(*)=>E_COMNom.Value:=true)
	MainGui.AddUpDown("Range1-99",1)
	MainGui.AddButton("xs y+5 w90","Дополнительно").OnEvent("Click",AddGuiShow)
	MainGui.AddButton("x+10 yp w90","Подключить").OnEvent("Click",SBAceptSettings)
	(_text_:=MainGui.AddText("xp-98 y+6 w187","`n`n")).OnEvent("Click",SBDisconnectCOM)

	; Отправить данные в порт ;
	MainGui.AddGroupBox("xm y+15 w210 h" E_Gr_Snd_h,"Отправить данные в порт")
	ZeroState:=MainGui.AddText("xp+5 yp+22 BackgroundFFFFFF +0x800000 Right",0)
	ZeroState.Visible:=false
	(E_DataToSend:=MainGui.AddEdit("x+-1 yp-2 w190 h" E_1_h)).OnEvent("Change",EditFilter)

	(RTU_Elems:=[]).Length:=24
	(RTU_Elems[1]:=MainGui.AddButton("xm+22 yp-4","Найти")).OnEvent("Click",FindAddress)
	RTU_Elems[2]:=MainGui.AddText("x+3 yp+4","Адрес DEC:")
	RTU_Elems[3]:=MainGui.AddText("xp+35 y+7","HEX:")
	(RTU_Elems[4]:=MainGui.AddEdit("xm+130 yp-24 w70 Number Limit3 vRTU_SlaveAdressDEC")).OnEvent("Change",ChangeValue)
	RTU_Elems[5]:=MainGui.AddUpDown("Range0-255 Wrap",1)
	(RTU_Elems[6]:=MainGui.AddEdit("xp y+ w70 vRTU_SlaveAdressHEX Limit2",1)).OnEvent("Change",ChangeValue)

	RTU_Elems[7]:=MainGui.AddText("xm+10 yp+15","Команда:")
	(RTU_Elems[8]:=MainGui.AddDropDownList("xm+10 y+ w190 Choose3 vRTU_Command AltSubmit",RTU_Command_List)).OnEvent("Change",AddCSSelect)

	RTU_Elems[9]:=MainGui.AddText("xm+19 y+10","Начальный рег. DEC:")
	(RTU_Elems[24]:=MainGui.AddButton("xp y+7 h13 w40","Скан")).OnEvent("Click",ScanRegister)
	RTU_Elems[10]:=MainGui.AddText("x+45 yp","HEX:")
	(RTU_Elems[11]:=MainGui.AddEdit("xm+130 yp-24 w70 Number Limit5 vRTU_StartRegDEC",1)).OnEvent("Change",ChangeValue)
	RTU_Elems[12]:=MainGui.AddUpDown("Range0-65535 Wrap 0x80",0)
	(RTU_Elems[13]:=MainGui.AddEdit("xp y+ w70 vRTU_StartRegHEX Limit4",0)).OnEvent("Change",ChangeValue)

	RTU_Elems[14]:=MainGui.AddText("xm+10 y+10","Кол-во регистров DEC:")
	RTU_Elems[15]:=MainGui.AddText("xp+94 y+7","HEX:")
	(RTU_Elems[16]:=MainGui.AddEdit("xm+130 yp-24 w70 Number Limit5 vRTU_RegNumDEC",0)).OnEvent("Change",ChangeValue)
	RTU_Elems[17]:=MainGui.AddUpDown("Range1-100 Wrap 0x80",1)
	(RTU_Elems[18]:=MainGui.AddEdit("xp y+ w70 vRTU_RegNumHEX Limit4",1)).OnEvent("Change",ChangeValue)

	RTU_Elems[19]:=MainGui.AddText("xm+10 yp+15","Значение:")
	RTU_Elems[20]:=MainGui.AddCheckbox("xm+10 y+" E_RTU_Val_y " vBeliveMe","Данным верить")
	(RTU_Elems[21]:=MainGui.AddButton("x+5 yp h13","ON")).OnEvent("Click",CoilON)
	(RTU_Elems[22]:=MainGui.AddButton("x+5 yp h13","OFF")).OnEvent("Click",CoilOFF)

	RTU_E_Reg:=[RTU_Elems[14],RTU_Elems[15],RTU_Elems[16],RTU_Elems[17],RTU_Elems[18]]
	RTU_E_Val:=[RTU_Elems[19],RTU_Elems[20],RTU_Elems[21],RTU_Elems[22],E_DataToSend]
	RTU_E_Coil:=[RTU_Elems[21],RTU_Elems[22]]
	DisElems(RTU_E_Coil)

	(ChoiceFormat_Elems:=[]).Length:=4
	(ChoiceFormat_Elems[1]:=MainGui.AddRadio("xm+10 y+5 vChoiceFormat","SYM")).OnEvent("Click",ToSYM)
	(ChoiceFormat_Elems[2]:=MainGui.AddRadio("x+5 yp","DEC")).OnEvent("Click",ToDEC)
	(ChoiceFormat_Elems[3]:=MainGui.AddRadio("x+5 yp Checked","HEX")).OnEvent("Click",ToHEX)
	(ChoiceFormat_Elems[4]:=MainGui.AddRadio("x+5 yp","BIN")).OnEvent("Click",ToBIN)
	PreviousConversion:="hex"
	(Dec_Elems:=[]).Length:=8
	Dec_Elems[1]:=MainGui.AddGroupBox("xm+10 y+2 w190 h55","DEC")
	(Dec_Elems[2]:=DECU:=MainGui.AddRadio("xm+20 yp+15","Unsigned")).OnEvent("Click",ChooseDEC)
	(Dec_Elems[3]:=DECS:=MainGui.AddRadio("x+5 yp","Signed")).OnEvent("Click",ChooseDEC)
	(Dec_Elems[4]:=DECF:=MainGui.AddRadio("x+5 yp","Float")).OnEvent("Click",ChooseDEC)
	(Dec_Elems[5]:=DEC1:=MainGui.AddRadio("xm+20 y+5 Group","1")).OnEvent("Click",ConvertToDEC)
	(Dec_Elems[6]:=DEC2:=MainGui.AddRadio("x+5 yp","2")).OnEvent("Click",ConvertToDEC)
	(Dec_Elems[7]:=DEC4:=MainGui.AddRadio("x+5 yp","4")).OnEvent("Click",ConvertToDEC)
	(Dec_Elems[8]:=DEC8:=MainGui.AddRadio("x+5 yp","8	 Bytes")).OnEvent("Click",ConvertToDEC)
	VisElems(Dec_Elems,false)

	MainGui.AddText("xm+10 y+10","Добавить контрольную сумму:")
	(MainGui.AddDropDownList("xp y+5 w190 vAddCS Choose1 AltSubmit",["Нет","CRC-8","CRC-16","Modbus RTU","Modbus RTU шаблон"])).OnEvent("Change",AddCSSelect)
	(CRC_Elems:=[]).Length:=2
	(CRC_Elems[1]:=MainGui.AddRadio("xp y+ vChoiceCSType Checked Section","Сумма")).OnEvent("Click",AddCSSelect)
	(CRC_Elems[2]:=MainGui.AddRadio("xp yp+15","Полином=")).OnEvent("Click",AddCSSelect)
	VisElems(CRC_Elems,false)

	(Polinom_Elems:=[]).Length:=8
	(Polinom_Elems[1]:=MainGui.AddCheckbox("x+ yp-15 Checked vRevIn","RevIn")).OnEvent("Click",SubmitAll)
	(Polinom_Elems[2]:=MainGui.AddCheckbox("x+ yp Checked vRevOut","RevOut")).OnEvent("Click",SubmitAll)
	(Polinom_Elems[3]:=MainGui.AddEdit("xp-47 y+ w46 Limit4 vPolynom","8005")).OnEvent("Change",SubmitAll)
	Polinom_Elems[4]:=MainGui.AddText("x+5 yp+2","init=")
	(Polinom_Elems[5]:=MainGui.AddEdit("x+ yp-2 w46 Limit4 vInitVal","FFFF")).OnEvent("Change",SubmitAll)
	Polinom_Elems[6]:=MainGui.AddText("xp-115 y+2","XorOut=")
	(Polinom_Elems[7]:=MainGui.AddEdit("x+ yp-2 w46 Limit4 vXorOut","0000")).OnEvent("Change",SubmitAll)
	(Polinom_Elems[8]:=MainGui.AddCheckbox("x+ yp+4 vRevPoly","RevPoly")).OnEvent("Click",SubmitAll)
	VisElems(Polinom_Elems,false)

	MainGui.AddButton("xm+10 y+5 w120 h23","Отправить 1 раз").OnEvent("Click",SBSendData)
	MainGui.AddButton("x+ yp w69 h23 vSBCyckle","Циклично").OnEvent("Click",SBSendDataR)
	MainGui.AddEdit("xp y+0 w69 h15 Limit8 Number center vInterval","150ms").OnEvent("Change",SubmitAll)

	(RTU_Elems[23]:=MainGui.AddButton("xm+10 ys+10","Карта регистров")).OnEvent("Click",MBMGuiShow)
	VisElems(RTU_Elems,false)

	; Буфер приёма COM-порта ;
	MainGroupBox:=MainGui.AddGroupBox("xm+220 ym w720 h" hGroupBuffer_h,"Буфер приёма COM-порта")
	(E_Bufinfo:=MainGui.AddText("xp+10 yp+20 w150 Section","В обработке 0.")).OnEvent("Click",StopProcessing)
	MainGui.AddCheckbox("x+10 yp vAutoSkip Checked","Пропускать пакеты больше ").OnEvent("Click",SubmitAll)
	MainGui.AddEdit("x+1 yp-3 w60 vMaxPackageLength",256).OnEvent("Change",SubmitAll)
	MainGui.AddText("x+1 ys"," байт")

	MainGui.AddCheckbox("xs y+9 vShowSended Section","Показывать отправленные пакеты").OnEvent("Click",SubmitAll)
	local LVClmnSzs
	LVColumns:=["N","№_byte","Description",
				"BIN","SYM","HEX","DEC",
				"WORD_10","WORD_01","INT_10","INT_01",
				"DWORD_3210","DWORD_1032","DWORD_2301","DWORD_0123",
				"DINT_3210","DINT_1032","DINT_2301","DINT_0123",
				"Float_3210","Float_1032","Float_2301","Float_0123"]
	LVClmnSzs:=[75,0,50,
				60,20,37,32,
				50,5,50,5,
				20,5,5,5,
				20,5,5,5,
				80,80,80,80]
	LVVarList:=[]
	loop LVColumns.Length
		LVVarList.Push("LV_" LVColumns[a_index])
	typesize:={ LV_DEC:1,LV_WORD_10:2,LV_WORD_01:2,LV_INT_10:2,LV_INT_01:2,
				LV_DWORD_3210:4,LV_DWORD_1032:4,LV_DWORD_2301:4,LV_DWORD_0123:4,
				LV_DINT_3210:4,LV_DINT_1032:4,LV_DINT_2301:4,LV_DINT_0123:4,
				LV_Float_3210:4,LV_Float_1032:4,LV_Float_2301:4,LV_Float_0123:4}
	typeorder:={ LV_DEC:"0",LV_WORD_10:"10",LV_WORD_01:"01",LV_INT_10:"10",LV_INT_01:"01",
				LV_DWORD_3210:"3210",LV_DWORD_1032:"1032",LV_DWORD_2301:"2301",LV_DWORD_0123:"0123",
				LV_DINT_3210:"3210",LV_DINT_1032:"1032",LV_DINT_2301:"2301",LV_DINT_0123:"0123",
				LV_Float_3210:"3210",LV_Float_1032:"1032",LV_Float_2301:"2301",LV_Float_0123:"0123"}

	LVOptions:="xp y+7 w350 h" E_Text_h " +" LVS_EX_DOUBLEBUFFER " -" LVS_EX_HEADERDRAGDROP
	LVOptions.=" AltSubmit grid Count" Rownums " NoSortHdr ReadOnly -Multi"
	_List_:=MainGui.AddListView(LVOptions,LVColumns)
	_List_.OnEvent("ItemSelect",LV_ItemSelect)
	_List_.OnEvent("ContextMenu",LV_ContextMenu)
	_List_.SetImageList(ImageListID)
	_List_.Column:=0
	_List_.Item:=0
	LV_ByteNum:=0
	loop 300
		_List_.Add("Icon" a_index,,,a_index,,chr(a_index),format("0x{:02x}",a_index))

	loop LVClmnSzs.Length
		_List_.ModifyCol(a_index,LVClmnSzs[a_index])

	; Разделитель 1
	Progress:=MainGui.AddProgress("x+0 yp w20 h" E_Text_h " cNavy backgroundSilver Vertical")

	MainGui.AddCheckbox("x+0 ys Checked vAddCRLF","Добавить перевод строки после каждого пакета")
	MainGui.SetFont("s" FontSize+4,"Courier New")
	_InText_:=MainGui.AddEdit("xp y+7 w330 h" E_Text_h " HScroll VScroll ReadOnly")
	_InText_.Info:="text"
	MainGui.SetFont("s" FontSize,"Tahoma")

	(SBContinueScrol:=MainGui.AddButton("xp-370 y+10 w200","Продолжить прокрутку")).OnEvent("Click",ContinueScrol)
	(SBUpdate:=MainGui.AddButton("x+10 yp w490","Обновить")).OnEvent("Click",Update)

	MainGui.Opt("+MinSize")
	MainGui.Show()
	StartPosX:=StartPosY:=0
}
VisElems(Elems,Vis:=true)
{
	loop Elems.Length
		Elems[a_index].Visible:=Vis
}
DisElems(Elems,Dis:=true)
{
	loop Elems.Length
		Elems[a_index].Enabled:=!Dis
}

CreateAddGui()
{
	global
	AddGui:=Gui("-MinimizeBox -MaximizeBox +owner" MainGui.Hwnd)
	AddGui.Title:="Параметры порта"
	AddGui.MarginX:=10
	AddGui.MarginY:=10
	AddGui.SetFont("s" FontSize,"Tahoma")
	AddGui.OnEvent("Escape",(*)=>AddGui.Hide())

	AddGui.AddText("xm ym w120","Скорость передачи:")
	(E_Baud:=AddGui.AddDropDownList("x+3 yp-3 w195 Choose14 ",Device.Baud_List)).OnEvent("Change",RecalcTOT)
	AddGui.AddText("xm y+10 w120","Контрольные биты:")
	Paritys:=["N (None) - без проверки"
	,"E (EVEN) - проверка на четность"
	,"O (Odd) - проверка на нечетность"
	,"M (MARk) - бит всегда 1"
	,"S (SPACE) - бит всегда 0"]
	(E_Parity:=AddGui.AddDropDownList("x+3 yp-3 w195 Choose1",Paritys)).OnEvent("Change",RecalcTOT)
	AddGui.AddText("xm y+10 w120","Число бит на символ:")
	(E_ByteSize:=AddGui.AddDropDownList("x+3 yp-3 w195 Choose4",Device.ByteSize_List)).OnEvent("Change",RecalcTOT)
	AddGui.AddText("xm y+10 w120","Число стоповых бит:")
	(E_StopBits:=AddGui.AddDropDownList("x+3 yp-3 w195 Choose1",["1","2"])).OnEvent("Change",RecalcTOT)
	AddGui.AddText("xm y+10 w120","ReadIntervalTimeout:")
	(E_ReadIT:=AddGui.AddEdit("x+3 yp-3 w50",-1)).OnEvent("Change",RecalcTOT)
	AddGui.AddText("x+5 yp+3 w20","ms")
	E_CalcIT:=AddGui.AddText("x+10 yp w120","Расчетный = 1 ms")
	AddGui.AddButton("xm y+10 w80","Поумолчанию").OnEvent("Click",SetDefaultCOMSett)
	AddGui.AddButton("x+65 yp w80 Default","Применить").OnEvent("Click",AceptAddSettings)
	AddGui.AddButton("x+10 yp w80","Закрыть").OnEvent("Click",(*)=>AddGui.Hide())
}
AddGuiShow(*)
{
	AddGui.Show()
}

CreateFiltGui()
{
	global
	FiltGui:=Gui("-MinimizeBox -MaximizeBox +owner" MainGui.Hwnd)
	FiltGui.Title:="Фильтровать буфер приема"
	FiltGui.MarginX:=10
	FiltGui.MarginY:=10
	FiltGui.SetFont("s" FontSize,"Tahoma")
	FiltGui.OnEvent("Escape",(*)=>FiltGui.Hide())
	FiltGui.SubFunc:="SubmitAll"

	(Filt_Elems:=[]).Length:=4
	FiltGui.AddCheckbox("xm ym v_Addres_EN","Фильтровать пакеты по Byte_№1/`"Адресу`"").OnEvent("Click",SubmitAll)
	FiltGui.AddEdit("xm+255 yp-3 w70 Number Limit3 v_AddresDEC").OnEvent("Change",ChangeValue)
	FiltGui.AddUpDown("Range1-255 Wrap 0x80",1)
	FiltGui.AddEdit("xp y+1 w70 v_AddresHEX Limit2",1).OnEvent("Change",ChangeValue)
	FiltGui.AddCheckbox("xm y+20 v_Command_EN","Фильтровать пакеты по Byte_№2/`"Команде`"").OnEvent("Click",SubmitAll)
	FiltGui.AddEdit("xm+255 yp-3 w70 Number Limit3 v_CommandDEC").OnEvent("Change",ChangeValue)
	FiltGui.AddUpDown("Range1-255 Wrap 0x80",1)
	FiltGui.AddEdit("xp y+1 w70 v_CommandHEX Limit2",1).OnEvent("Change",ChangeValue)
	(Filt_Elems[1]:=FiltGui.AddDropDownList("xp-200 yp w195 v_CommandRTU Choose3 AltSubmit",RTU_Command_List)).OnEvent("Change",AddCSSelect)
	FiltGui.AddCheckbox("xm y+20 v_Byte_EN","Фильтровать по Byte_№3/`"Кол-во байт`"").OnEvent("Click",SubmitAll)
	FiltGui.AddEdit("xm+255 yp-3 w70 Number Limit3 v_ByteDEC").OnEvent("Change",ChangeValue)
	FiltGui.AddUpDown("Range0-255 Wrap 0x80",1)
	FiltGui.AddEdit("xp y+1 w70 v_ByteHEX Limit2",1).OnEvent("Change",ChangeValue)
	(Filt_Elems[2]:=FiltGui.AddRadio("xm y+20 Checked v_Message_EN","Принимать все")).OnEvent("Click",SubmitAll)
	(Filt_Elems[3]:=FiltGui.AddRadio("xp y+5","Принимать только ответы слейва")).OnEvent("Click",SubmitAll)
	(Filt_Elems[4]:=FiltGui.AddRadio("xp y+5","Принимать только запросы мастера")).OnEvent("Click",SubmitAll)
	FiltGui.AddCheckbox("xp y+15 v_CRC_EN","Не принимать ошибки контрольной суммы").OnEvent("Click",SubmitAll)
	FiltGui.AddCheckbox("xp y+5 v_CRC_DIS","Принимать только ошибки CRC").OnEvent("Click",SubmitAll)
	FiltGui.AddCheckbox("xp y+15 v_Float Checked","Фильтровать Float, если значения больше").OnEvent("Click",SubmitAll)
	FiltGui.AddEdit("x+5 yp-3 w85 vFloatFilter",1000000000).OnEvent("Change",ChangeValue)
	FiltGui.AddButton("xm+255 y+20 w70","Ok").OnEvent("Click",(*)=>FiltGui.Hide())
	VisElems(Filt_Elems,false)
	Filt_E_lems:=[Filt_Elems[2],Filt_Elems[3],Filt_Elems[4]]
}
FiltGuiShow(*)
{
	FiltGui.Show()
}

CreateMBMGui()
{
	global

	MBMRmi:={MBMModGuiShow:"Редактировать"
	,MBMModAddrGuiShow:"Изменить адрес"
	,LVMBCopyCell:"Копировать текст ячейки"
	,MBMShowGraph:"Показать график"
	,MBMDeleteItem:"Удалить элемент запроса`tDel"
	,MBMDeleteItemE:"Удалить все элементы запроса кроме выбранного"
	,MBMDeleteItems:"Удалить запрос`tShift+Del"}

	MBMRmenu:=Menu()
	MBMRmenu.Add("Добавить",MBMAddGuiShow)
	MBMRmenu.Add(MBMRmi.MBMModGuiShow,MBMModGuiShow)
	MBMRmenu.Add()
	MBMRmenu.Add(MBMRmi.MBMModAddrGuiShow,MBMModAddrGuiShow)
	MBMRmenu.Add(MBMRmi.LVMBCopyCell,LVMBCopyCell)
	MBMRmenu.Add(MBMRmi.MBMShowGraph,MBMShowGraph)
	MBMRmenu.Add()
	MBMRmenu.Add(MBMRmi.MBMDeleteItem,MBMDeleteItem)
	MBMRmenu.Add(MBMRmi.MBMDeleteItemE,MBMDeleteItemE)
	MBMRmenu.Add(MBMRmi.MBMDeleteItems,MBMDeleteItems)
	MBMRmenu.Add()
	MBMRmenu.Add("Удалить все элементы без значений",MBMDeleteAllEmptyItems)
	MBMRmenu.Add("Очистить таблицу",MBMDeleteAllItems)
	MBMRmenu.SetIcon("Добавить","shell32.dll",ICON_NEW)
	MBMRmenu.SetIcon(MBMRmi.MBMModGuiShow,"shell32.dll",ICON_REGISTER)
	MBMRmenu.SetIcon(MBMRmi.MBMShowGraph,"shell32.dll",ICON_GRAFDRAW)
	MBMRmenu.SetIcon(MBMRmi.MBMDeleteItem,"shell32.dll",ICON_X)
	MBMRmenu.SetIcon(MBMRmi.MBMDeleteItemE,"shell32.dll",ICON_DELETE_E)
	MBMRmenu.SetIcon(MBMRmi.MBMDeleteItems,"shell32.dll",ICON_CRC_ERROR)
	MBMRmenu.SetIcon("Удалить все элементы без значений","shell32.dll",ICON_CLEAR)
	MBMRmenu.SetIcon("Очистить таблицу","shell32.dll",ICON_CLEAR)

	MBMFileMenu:=Menu()
	MBMFileMenu.Add("Открыть...",MBMOpenFile)
	MBMFileMenu.Add("Сохранить...",MBMSaveFile)
	MBMFileMenu.Add("Сохранить без истории значений...",MBMSaveFile)
	MBMFileMenu.Add()
	MBMFileMenu.Add("Количество знаков после запятой...",SetFF)
	MBMFileMenu.Add()
	MBMFileMenu.Add("Выход",(*)=>MBMGui.Hide())
	MBMFileMenu.SetIcon("Открыть...","shell32.dll",ICON_OPEN)
	MBMFileMenu.SetIcon("Сохранить...","shell32.dll",ICON_SAVE)
	MBMFileMenu.SetIcon("Сохранить без истории значений...","shell32.dll",ICON_SAVE)
	MBMFileMenu.SetIcon("Выход","shell32.dll",ICON_EXIT)

	MBMMode:=Menu()
	MBMMode.Add("Сканирование",SWMBMMode,"Radio")
	MBMMode.Add("Мастер",SWMBMMode,"Radio")
	MBMMode.Add("Слейв",SWMBMMode,"Radio")
	MBMMode.Add()
	MBMMode.Add("Ставить галочки при добавлении новых запросов",SWMBMAutoV)
	MBMMode.Add("Снять все галочки",MBMUncheckAll)
	MBMMode.Add("Поставить все галочки",MBMCheckAll)
	MBMMode.Check("Ставить галочки при добавлении новых запросов")
	MBMMode.Check("Сканирование")

	MBMConnection:=Menu()
	MBMConnection.Add("Пуск",MBMStart)
	MBMConnection.Add("Стоп",MBMStop)
	MBMConnection.Add("Задать таймаут",MBMModTimeOutGuiShow)
	MBMConnection.Add()
	MBMConnection.Add("Отключить",SBDisconnectCOM)
	MBMConnection.Add("Подключить",SBAceptSettings)
	MBMConnection.SetIcon("Пуск","shell32.dll",ICON_START)
	MBMConnection.SetIcon("Стоп","shell32.dll",ICON_STOP)
	MBMConnection.Disable("Пуск")
	MBMConnection.Disable("Стоп")
	
	MBMMenuBar:=MenuBar()
	MBMMenuBar.Add("Файл",MBMFileMenu)
	MBMMenuBar.Add("Регистры",MBMRmenu)
	MBMMenuBar.Add("Режим",MBMMode)
	MBMMenuBar.Add("Связь",MBMConnection)
	MBMMenuBar.Add("Справка",HelpMenu)

	MBMGui:=Gui("+Resize +MinSize400x250") ; +owner" MainGui.Hwnd)
	MBMGui.Title:="Карта регистров Modbus"
	MBMGui.OnEvent("Close",MBMGuiHide)
	MBMGui.OnEvent("Escape",MBMGuiHide)
	MBMGui.OnEvent("Size",MBMGui_Size)
	MBMGui.Menubar:=MBMMenuBar
	MBMGui.MarginX:=0
	MBMGui.MarginY:=0
	MBMGui.SetFont("s" FontSize,"Tahoma")
	StMBMBar:=MBMGui.AddStatusBar()
	StMBMBar.SetText("Режим: сканирование")
	LVMBMColumns:=["Адрес","ID","Тип регистра","Количество регистров","№ регистра","Стартовый байт",
		 "Тип данных","Значение","Значение HEX","Значение BIN",
		 "Актуальность","Коментарий"]
	LVMBMOptions:="xm ym w870 h600 +" LVS_EX_DOUBLEBUFFER " -" LVS_EX_HEADERDRAGDROP
	LVMBMOptions.=" AltSubmit grid Count256 NoSortHdr ReadOnly Checked -Multi"
	_MBMList_:=MBMGui.AddListView(LVMBMOptions,LVMBMColumns)
	_MBMList_.OnEvent("ItemSelect",LVMB_ItemSelect)
	_MBMList_.OnEvent("ContextMenu",LVMB_ContextMenu)
	_MBMList_.OnEvent("ItemCheck",LVMB_ItemCheck)
	_MBMList_.OnEvent("DoubleClick",LVMB_DoubleClick)
	_MBMList_.OnNotify(LVN_KEYDOWN:=-155,LVMB_LVN_KEYDOWN)

	_MBMList_.Column:=0
	_MBMList_.Item:=0
	_MBMList_.SetImageList(ImageListID)
	_MBMList_.ModifyCol(1,60) ; Адрес.
	_MBMList_.ModifyCol(2,0) ; ID.
	_MBMList_.ModifyCol(3,20) ; Тип регистра.
	_MBMList_.ModifyCol(4,40) ; Количество регистров.
	_MBMList_.ModifyCol(5,60) ; № регистра.
	_MBMList_.ModifyCol(6,50) ; Offset.
	_MBMList_.ModifyCol(7,70) ; Тип данных.
	_MBMList_.ModifyCol(8,70) ; Значение.
	_MBMList_.ModifyCol(9,75) ; Значение HEX.
	_MBMList_.ModifyCol(10,130) ; Значение BIN.
	_MBMList_.ModifyCol(11,19) ; Актуальность.
	_MBMList_.ModifyCol(12,250) ; Коментарий.
	MBMRmenuSwitch()
}
MBMGuiShow(*)
{
	MBMGui.Show()
	SetTimer MBMUpdateValues,100
}
MBMGuiHide(*)
{
	MBMGui.Hide()
	SetTimer MBMUpdateValues,0
	MBMStop()
}

CreateMBMAddGui()
{
	global
	MBMAddGui:=Gui("-MinimizeBox -MaximizeBox +owner" MBMGui.Hwnd)
	MBMAddGui.OnEvent("Escape",MBMModGuiHide)
	MBMAddGui.OnEvent("Close",MBMModGuiHide)
	MBMAddGui.MarginX:=10
	MBMAddGui.MarginY:=10
	MBMAddGui.SetFont("s" FontSize,"Tahoma")
	MBMAddGui.SubFunc:="ChangeMBMAdd"

	MBMAddGui.AddGroupBox("xm ym w210 h196","Запрос")
	MBMAddGui.AddText("xp+69 yp+22","Адрес DEC:")
	MBMAddGui.AddText("xp+35 y+7","HEX:")
	MBMAddGui.AddEdit("xm+130 yp-24 w70 Number Limit3 vMBM_SlaveAdressDEC").OnEvent("Change",ChangeValue)
	MBMAddGui.AddUpDown("Range0-255 Wrap",1)
	MBMAddGui.AddEdit("xp y+ w70 vMBM_SlaveAdressHEX Limit2",1).OnEvent("Change",ChangeValue)

	MBMAddGui.AddText("xm+10 yp+15","Команда:")
	MBMAddGui.AddDropDownList("xm+10 y+ w190 Choose3 vMBM_Command AltSubmit",RTU_Command_List).OnEvent("Change",ChangeMBMAdd)

	MBMAddGui.AddText("xm+19 y+10","Начальный рег. DEC:")
	MBMAddGui.AddText("xp+85 y+7","HEX:")
	MBMAddGui.AddEdit("xm+130 yp-24 w70 Number Limit5 vMBM_StartRegDEC",1).OnEvent("Change",ChangeValue)
	MBMAddGui.AddUpDown("Range0-65535 Wrap 0x80",0)
	MBMAddGui.AddEdit("xp y+ w70 vMBM_StartRegHEX Limit4",0).OnEvent("Change",ChangeValue)

	MBMAddGui.AddText("xm+10 y+10","Кол-во регистров DEC:")
	MBMAddGui.AddText("xp+94 y+7","HEX:")
	MBMAddGui.AddEdit("xm+130 yp-24 w70 Number Limit5 vMBM_RegNumDEC",0).OnEvent("Change",ChangeValue)
	MBMAddGui.AddUpDown("Range1-100 Wrap 0x80",1)
	MBMAddGui.AddEdit("xp y+ w70 vMBM_RegNumHEX Limit4",1).OnEvent("Change",ChangeValue)

	MBMAddGui.AddText("x+25 ym+22 Section w100 Right","Стартовый байт:")
	MBMAddGui.AddEdit("x+2 yp-2 w80 Number Limit5 vMBM_StartByte",0).OnEvent("Change",ChangeMBMAdd)
	MBMAddGui.AddUpDown("Wrap 0x80",0)
	MBMTypes:=LVColumns.Clone()
	MBMTypes.RemoveAt(1,6)
	MBMTypes2:=MBMTypes.Clone()
	MBMTypes2.RemoveAt(6,12)
	MBMTypes3:=MBMTypes2.Clone()
	MBMTypes3.RemoveAt(2,4)
	MBMAddGui.AddText("xs y+5 w100 Right","Тип данных:")
	MBMAddGui.AddDropDownList("x+2 yp-2 w80 Choose1 vMBM_Type",MBMTypes2).OnEvent("Change",ChangeMBMAdd)
	MBMAddGui.AddText("xs y+5","Коментарий:")
	MBMAddGui.AddEdit("xs y+2 w180 h83 +Multi vMBM_Comment",0)

	(MBMAddGuiAdd:=MBMAddGui.AddButton("xs y+5 w90","Добавить")).OnEvent("Click",MBMAddItem)
	(MBMAddGuiMod:=MBMAddGui.AddButton("xp yp w90","Изменить")).OnEvent("Click",MBMAceptItem)
	MBMAddGui.AddButton("x+3 yp w90","Отмена").OnEvent("Click",MBMModGuiHide)
}
MBMAddGuiShow(*)
{
	MBMEditItem()
	MBMAddGui.__Item["MBM_Comment"].Value:=""
	MBMAddGuiAdd.Visible:=true
	MBMAddGuiMod.Visible:=false
	MBMAddGui.Title:="Добавить запрос"
	MBMAddGui.Show()
}
MBMModGuiShow(*)
{
	MBMEditItem()
	MBMAddGuiAdd.Visible:=false
	MBMAddGuiMod.Visible:=true
	MBMAddGui.Title:="Редактировать запрос"
	MBMAddGui.Show()
}
MBMModGuiHide(*)
{
	MBMAddGui.Hide()
}

CreateMBMModAddrGui()
{
	global
	MBMModAddrGui:=Gui("-MinimizeBox -MaximizeBox +owner" MBMGui.Hwnd)
	MBMModAddrGui.OnEvent("Escape",(*)=>MBMModAddrGui.Hide())
	MBMModAddrGui.MarginX:=10
	MBMModAddrGui.MarginY:=10
	MBMModAddrGui.SetFont("s" FontSize,"Tahoma")
	MBMModAddrGui.AddText("xm ym","Изменить адреса ВСЕХ запросов")
	MBMModAddrGui.AddText("xm+20 y+10 Section","с адресом")
	MBMModAddrGui.AddEdit("x+2 yp-3 Center ReadOnly vOld",1234)
	MBMModAddrGui.AddText("x+2 ys","на:")
	MBMModAddrGui.AddEdit("x+1 yp-3 Center Number -Wrap Limit3 vNew",1234)
	MBMModAddrGui.AddButton("x+-124 y+10 w60 Default","Ок").OnEvent("Click",MBMAceptAddr)
	MBMModAddrGui.AddButton("x+5 yp w60","Отмена").OnEvent("Click",(*)=>MBMModAddrGui.Hide())
}

MBMModAddrGuiShow(*)
{
	MBMItem:=GetMBMItem()
	if MBMItem[1]
	{
		Info:=GetMBMInfo(MBMItem[1])
		MBMModAddrGui.__Item["Old"].Value:=Info.Address
		MBMModAddrGui.__Item["New"].Value:=""
		MBMModAddrGui.__Item["New"].Focus()
		OldMBMAddress:=Info.Address
		MBMModAddrGui.Show()
	}
}

CreateMBMModTimeOutGui()
{
	global
	MBMModTimeOutGui:=Gui("-MinimizeBox -MaximizeBox +owner" MBMGui.Hwnd)
	MBMModTimeOutGui.OnEvent("Escape",(*)=>MBMModTimeOutGui.Hide())
	MBMModTimeOutGui.MarginX:=10
	MBMModTimeOutGui.MarginY:=10
	MBMModTimeOutGui.SetFont("s" FontSize,"Tahoma")
	MBMModTimeOutGui.AddText("xm ym Section","Время таймаута режима `"Мастер`":")
	MBMModTimeOutGui.AddEdit("x+1 yp-3 w50 Center Number vNew",MBMTime_Out)
	MBMModTimeOutGui.AddText("x+1 ys","ms")
	MBMModTimeOutGui.AddButton("x+-124 y+10 w60 Default","Ок").OnEvent("Click",MBMAceptTimeOut)
	MBMModTimeOutGui.AddButton("x+5 yp w60","Отмена").OnEvent("Click",(*)=>MBMModTimeOutGui.Hide())
}
MBMModTimeOutGuiShow(*)
{
	MBMModTimeOutGui.__Item["New"].Value:=MBMTime_Out
	MBMModTimeOutGui.Show()
}
MBMAceptTimeOut(*)
{
	global MBMTime_Out
	Time_out:=MBMModTimeOutGui.Submit()
	if IsInteger(Time_out.New)
		MBMTime_Out:=Time_out.New
	if (MBMTime_Out<100)
		MBMTime_Out:=100
	if (MBMTime_Out>10000)
		MBMTime_Out:=10000
}

CreateMBMChaValGui()
{
	global
	MBMChaValGui:=Gui("-MinimizeBox -MaximizeBox +owner" MBMGui.Hwnd)
	MBMChaValGui.OnEvent("Escape",(*)=>MBMChaValGui.Hide())
	MBMChaValGui.Title:="Изменить значение"
	MBMChaValGui.MarginX:=10
	MBMChaValGui.MarginY:=10
	MBMChaValGui.SetFont("s" FontSize,"Tahoma")

	local X1:=Y1:=W1:=H1:=0,ES:=3
	MBMChaValGui.AddText("","Новое значение:")
	MBMChaValGui.AddText("xm+15 y+5 Section","DEC")
	MBMChaValGui.AddEdit("xm y+5 vMBMNewValDEC center -vscroll -Wrap","000000000000").OnEvent("Change",ChangeValue)
	MBMChaValGui.AddEdit("x+2 yp vMBMNewValHEX center -vscroll -Wrap Limit8","0000000000").OnEvent("Change",ChangeValue)
	MBMChaValGui.AddEdit("x+2 yp vMBMNewValBIN center -vscroll -Wrap Limit35","00000000 00000000 00000000 00000000").OnEvent("Change",ChangeValue)
	MBMChaValGui.__Item["MBMNewValDEC"].isFloat:=false
	MBMChaValGui.__Item["MBMNewValHEX"].isFloat:=false
	MBMChaValGui.__Item["MBMNewValBIN"].isFloat:=false
	(MBMChaValGui.__item["MBMNewValHEX"]).GetPos(&X1,&Y1,&W1,&H1)
	MBMChaValGui.AddText("x" X1+15 " ys","HEX")
	(MBMChaValGui.__item["MBMNewValBIN"]).GetPos(&X1,&Y1,&W1,&H1)
	MBMChaValGui.AddText("x" X1+15 " ys","BIN")
	MBMChaValGui.AddButton("x" X1+W1-165 " y" Y1+H1+7 " w80 Default","Отправить").OnEvent("Click",MBMChaValSend)
	MBMChaValGui.AddButton("x+5 yp w80","Отмена").OnEvent("Click",(*)=>MBMChaValGui.Hide())
}

CreateMBMGenValGui()
{
	global
	MBMGenValGui:=Gui("-MinimizeBox -MaximizeBox +owner" MBMGui.Hwnd)
	MBMGenValGui.OnEvent("Escape",(*)=>MBMGenValGui.Hide())
	MBMGenValGui.Title:="Изменить значение"
	MBMGenValGui.MarginX:=10
	MBMGenValGui.MarginY:=10
	MBMGenValGui.SetFont("s" FontSize,"Tahoma")

	local X1:=Y1:=W1:=H1:=X2:=Y2:=W2:=H2:=0,ES:=3
	MBMGVRG:=[]
	MBMGVRG.Length:=3
	MBMGVRG[1]:=MBMGenValGui.AddRadio("xm ym -Wrap vMode Checked","Новое значение:")
	MBMGVRG[2]:=MBMGenValGui.AddRadio("xm y+10 -Wrap","Постоянное значение:")
	MBMGVRG[3]:=MBMGenValGui.AddRadio("xm y+10 -Wrap Section","Генерировать сигнал:")
	MBMGVRG[1].GetPos(&X1,&Y1,&W1,&H1)
	MBMGVRG[2].GetPos(&X2,&Y2,&W2,&H2)
	MBMGenValGui.AddEdit("x" X2+W2+5 " y" Y2-ES " vNewValDEC center -vscroll -wrap","000000000000").OnEvent("Change",ChangeValue)
	MBMGenValGui.AddEdit("x+2 yp vNewValHEX center -vscroll -wrap Limit8","0000000000").OnEvent("Change",ChangeValue)
	MBMGenValGui.AddEdit("x+2 yp vNewValBIN center -vscroll -wrap Limit35","00000000 00000000 00000000 00000000").OnEvent("Change",ChangeValue)
	MBMGenValGui.__Item["NewValDEC"].isFloat:=false
	MBMGenValGui.__Item["NewValHEX"].isFloat:=false
	MBMGenValGui.__Item["NewValBIN"].isFloat:=false
	(MBMGenValGui.__item["NewValDEC"]).GetPos(&X2,&Y2,&W2,&H2)
	MBMGenValGui.AddText("x" X2+15 " y" Y1 "","DEC")
	(MBMGenValGui.__item["NewValHEX"]).GetPos(&X2,&Y2,&W2,&H2)
	MBMGenValGui.AddText("x" X2+15 " y" Y1 "","HEX")
	(MBMGenValGui.__item["NewValBIN"]).GetPos(&X2,&Y2,&W2,&H2)
	MBMGenValGui.AddText("x" X2+15 " y" Y1 "","BIN")
	GenType:=["Синусоида","Меандр","Треугольник"]
	MBMGVRG[3].GetPos(&X2,&Y2,&W2,&H2)
	MBMGenValGui.AddDropDownList("x" X2+W2+5 " y" Y2-ES " vGenType AltSubmit Choose1",GenType)
	w:=280
	MBMGenValGui.AddGroupBox("xm ys+15 w" w " h153 Section",)
	MBMGenValGui.AddText("xm+10 yp+15","Период: от")
	MBMGenValGui.AddEdit("x+1 yp-" ES " w70 vPeriodMin center",5.0).OnEvent("Change",ChangeValue)
	MBMGenValGui.AddText("x+1 yp+" ES ""," до")
	MBMGenValGui.AddEdit("x+1 yp-" ES " w70 vPeriodMax center",20.0).OnEvent("Change",ChangeValue)
	MBMGenValGui.AddText("x+1 yp+" ES "","s")

	MBMGenValGui.AddText("xm+10 y+15","Скважность: от")
	MBMGenValGui.AddEdit("x+1 yp-" ES " w70 vDutyMin center",50).OnEvent("Change",ChangeValue)
	MBMGenValGui.AddText("x+1 yp+" ES ""," до")
	MBMGenValGui.AddEdit("x+1 yp-" ES " w70 vDutyMax center",50).OnEvent("Change",ChangeValue)
	MBMGenValGui.AddText("x+1 yp+" ES "","%")

	MBMGenValGui.AddText("xm+10 y+15","Амплитуда: от")
	MBMGenValGui.AddEdit("x+1 yp-" ES " w70 vAmpMin center",10).OnEvent("Change",ChangeValue)
	MBMGenValGui.AddText("x+1 yp+" ES ""," до")
	MBMGenValGui.AddEdit("x+1 yp-" ES " w70 vAmpMax center",100).OnEvent("Change",ChangeValue)
	MBMGenValGui.AddText("x+1 yp+" ES "","ед.")

	MBMGenValGui.AddText("xm+10 y+15","Сдвиг амплитуды:")
	MBMGenValGui.AddEdit("x+1 yp-" ES " w70 vOffset center",0).OnEvent("Change",ChangeValue)
	MBMGenValGui.AddText("x+1 yp+" ES "","ед.")

	MBMGenValGui.AddText("xm+10 y+15","Добавить шум:")
	MBMGenValGui.AddEdit("x+1 yp-" ES " w70 vNoise center",0.0).OnEvent("Change",ChangeValue)
	MBMGenValGui.AddText("x+1 yp+" ES "","ед.")

	(MBMGenValGui.__item["NewValBIN"]).GetPos(&X2,&Y2,&W2,&H2)
	MBMGenValGui.AddButton("x" X2+W2-165 " yp w80 Default","Применить").OnEvent("Click",MBMGenValAcept)
	MBMGenValGui.AddButton("x+5 yp w80","Отмена").OnEvent("Click",(*)=>MBMGenValGui.Hide())
}

CreateReturnPackGui()
{
	global
	ReturnPackGui:=Gui("-MinimizeBox -MaximizeBox +owner" MainGui.Hwnd)
	ReturnPackGui.OnEvent("Escape",(*)=>ReturnPackGui.Hide())
	ReturnPackGui.Title:="Вернуть пакеты"
	ReturnPackGui.MarginX:=10
	ReturnPackGui.MarginY:=10
	ReturnPackGui.SetFont("s" FontSize,"Tahoma")
	ReturnPackGui.AddText("xm ym vRetPack","Всего доступно 9999999999 пакетов.")
	ReturnPackGui.AddText("xm y+15","Вернуть")
	ReturnPackGui.AddRadio("Checked x+5 yp vChoise","все пакеты")
	ReturnPackGui.AddRadio("xp y+5 Section","с начала:")
	ReturnPackGui.AddRadio("xp y+5","с конца:")
	ReturnPackGui.AddEdit("x+10 yp-3 w70 Center Number vNum",100)
	ReturnPackGui.AddText("x+5 yp+3","пакетов")
	ReturnPackGui.AddButton("x+-124 y+10 w60 Default","Ок").OnEvent("Click",ReturnPack)
	ReturnPackGui.AddButton("x+5 yp w60","Отмена").OnEvent("Click",(*)=>ReturnPackGui.Hide())
}
ReturnPackGuiShow(*)
{
	ReturnPackGui.Show()
	ReturnPackGui.__Item["RetPack"].Value:="Всего доступно " Device.Package.Length " пакетов."
}
ReturnPack(*)
{
	Pack:=ReturnPackGui.Submit(true)
	if (Pack.Choise=1)
		Num:=-9999999999
	else if (Pack.Choise=2)
		Num:=Pack.Num
	else
		Num:=-Pack.Num
	Update()
	OnRecieve(Device,Number(Num))
}

SetCursor(Cursor:="NORMAL")
{
	static h_cursor:=Map()
	static Cur:={NORMAL:32512
							,IBEAM:32513
							,WAIT:32514
							,CROSS:32515
							,UP:32516
							,SIZENWSE:32642
							,SIZENESW:32643
							,SIZEWE:32644
							,SIZENS:32645
							,SIZEALL:32646
							,NO:32648
							,HAND:32649
							,APPSTARTING:32650}
	if !h_cursor.Count
	{
		for Name,Value in Cur.OwnProps()
			h_cursor[Value]:=DllCall("LoadCursor","Ptr",0,"Ptr",Value)
	}

	if Cur.HasOwnProp(Cursor)
		return DllCall("SetCursor","Ptr",h_cursor[Cur.%Cursor%],"UInt",32512,"Cdecl")
}

CreateAboutGui()
{
	global
	AboutGui:=Gui("-MinimizeBox -MaximizeBox +owner" MainGui.Hwnd)
	AboutGui.Title:="О программе"
	AboutGui.MarginX:=10
	AboutGui.MarginY:=10
	AboutGui.SetFont("s" FontSize,"Tahoma")
	AboutGui.OnEvent("Escape",(*)=>AboutGui.Hide())
	AboutGui.AddText("xm+40 ym","Com Port terminal`nВерсия: " Version "`n`nСоздатель: Alectric.")
	AboutGui.AddLink("xp y+5",'<a href="http://forum.script-coding.com">Серый форум</a>')
	AboutGui.AddEdit("xm y+5 h200 VScroll ReadOnly",LicenseText)
	AboutGui.AddButton("x+-80 y+5 w80 Default","Закрыть").OnEvent("Click",(*)=>AboutGui.Hide())
}
AboutGuiShow(*)
{
	AboutGui.Show()
}

CreateHelpGui()
{
	global
	HelpGui:=Gui("+Resize")
	HelpGui.Title:="Помощь COM Terminal v" Version
	HelpGui.MarginX:=10
	HelpGui.MarginY:=10
	HelpGui.SetFont("s" FontSize,"Tahoma")
	HelpGui.OnEvent("Escape",(*)=>HelpGui.Hide())
	HelpGui.OnEvent("Size",HelpGui_Size)
	HelpGui.TextMap:=Map()

	HelpTV:=HelpGui.AddTreeView("h400")
	HelpTV.OnEvent("ItemSelect",GetHelp)

	P1:=HelpTV.Add("Основное окно")
	HelpGui.TextMap[P1]:="
	(
		Т.к. программа написана на языке AutoHotKey.
		Обратите внимание, что при вызове оконных и контекстных меню программа полностью останавливает свою работу до пропадания этого меню.

		Но продолжает собирать данные в буфер за счет второго процесса.

		После пропадания меню собранные в фоне данные будут обработаны в программе.



		Программа написана без использования ИИ технологий. Поэтому в ней могут быть ошибки.

		Если в папке с программой появится одноименный текстовый файл с припиской `"_errorlog.txt`", присылайте содержимое файла на `"Серый форум`" (http://forum.script-coding.com) в тему, соответствующую этой программе или на почту (batnicc@mail.ru), возможно найду время исправить ошибки.
	)"
	HelpGui.TextMap[HelpTV.Add("Настройки COM-порта",P1)]:="
	(
		Сразу после запуска, программа начинает искать первое попавшееся USB-COM устройство и пытается подключиться к нему.

		В правой части окна отобразятся найденные варианты COM-портов.

		Вы можете указать нужный номер порта к которому нужно подключиться вручную, выбрав `"COM-порт №`" и указав номер.


		Нажмите кнопку `"Дополнительно`", чтобы настроить параметры подключения, такие как скорость, четность и т.д.


		Параметр `"ReadIntervalTimeout`" отвечает за реакцию программы на отсутствие поступления данных в порт.
		Значение `"-1`" означает автоматическое определение.

		Чем выше значение - тем программа дольше ждет следующего `"символа`" на входе в порт.

		Если это значение слишком большое входящие `"пакеты`" данных могут `"слипаться`" (порт примет 2 или более пакетов как один целый).
		В этом случае программа попытается распознать и разделить каждый пакет данных в отдельности, в таблице буфера приёма такие пакеты будут помечены как разделенные (смотрите в первом столбце).

		Если значение слишком мало порт примет `"рванные`" пакеты данных (часть целого пакета, а затем примет остаток данных).
		В этом случае программа попытается распознать и склеить их в один цельный, в таблице буфера приёма такие пакеты будут помечены как склеенные (смотрите в первом столбце).


		Под кнопками `"Дополнительно`" и `"Подключить`", будет отображаться информация о состоянии подключения к порту.

		Нажмите на эту область, чтобы принудительно отключить порт и остановить попытки программы подключиться к нему.
	)"
	HelpGui.TextMap[HelpTV.Add("Отправить данные в порт",P1)]:="
	(
		Вводите данные для отправки в порт в поле ввода.
		По умолчанию выбран формат ввода данных в шенадцатиричном виде `"HEX`".

		Выбирайте желаемый формат для поля ввода кнопками под ним.

		При каждом выборе введеные данные будут сконвертированны в новый выбранный формат.

		Выбор формата `"DEC`" сработает только после выбора дополнительных параметров данного формата.
		Выбор состоит из: беззнакового целого, целого со знаком и числа с плавающей точкой.
		А также выбор размерности в байтах.
		
		`tВыбор последовательности байт при отправке будет добавлен в будущем (может быть).


		Ниже следует выбор добавления к введенным данным контрольной суммы.

		При выборе контрольной суммы `"Modbus RTU/Modbus RTU шаблон`" появится кнопка для открытия окна карты регистров.


		При выборе `"Modbus RTU шаблон`" появится удобное меню для быстрого ввода стандартных запросов.
		Для отправки запросов на запись, не забудьте поставить галочку `"Данным верить`", иначе запрос не будет отправлен.

		При нажатии кнопки `"Найти`" программа начнет отправлять запросы с указанными параметрами, прибавляя номер адреса, начиная с текущего.

		При нажатии кнопки `"Скан`" программа начнет отправлять запросы с указанными параметрами, прибавляя номер начального регистра, начиная с текущего.

		Нажмите кнопку `"Отправить 1 раз`" и данные будут отправленны в порт.

		Нажмите кнопку `"Циклично`" чтобы отправка непрерывно повторялась с периодом указанным под кнопкой.
		Изменяйте этот период при необходимости. Чтобы изменения вступили в силу остановите и снова запустите отправку данных.
		Этот период, также, используется для кнопок `"Найти`" и `"Скан`" шаблона Modbus.
	)"
	HelpGui.TextMap[HelpTV.Add("Буфер приема COM-порта",P1)]:="
	(
		В левой части отображаются принятые данные в табличном виде с различными вариантами типов данных одновременно. Числа в конце типов данных отображают последовательность байт при чтении (смотрите подробнее в разделе `"Типы данных`").

		В правой части отображаются данные в виде текста.
		Можно поменять кодовую страницу для этого текста через меню `"Файл`"->`"Кодовая страница...`".

		Между ними отображается шкала заполненности таблицы.
		При переполнении шкалы таблица автоматически очистится.

		Также таблицу и текстовое поле можно очистить с помощью кнопки `"Обновить`", или через контекстное меню таблицы, или через меню `"Буфер приема`"->`"Очистить`".

		При очистке таблицы данные остаются в памяти программы и их можно вернуть в таблицу.

		Для возврата данных выберите пункт в меню `"Буфер приема`" или в контекстном меню, пункт `"Вернуть пакеты`". В открывшемся окне выберите сколько пакетов нужно вернуть.
		При возврате программа повторно обработает их. Если был открыт график, он заново отрисует все данные соответствующие фильтру (смотрите конец этого раздела).

		Чтобы удалить данные безвозвратно - выберите в меню соответствующий пункт.


		В верхней части показанно сколько пакетов еще не прошли обработку и отрисовку в таблицу.

		Вы можете отсеять пакеты от попадания в таблицу с помощью нескольких инструментов:
		`t1) Укажите допустимый размер пакета в полее ввода сверху в `"Пропускать пакеты больше`" и активируйте эту галочку. При этом принятый пакет будет отображен в таблице до указанного количества байт.
		`t2) Выберите в меню пункт `"Фильтровать данные`". В открывшемся окне выберите необходимые методы фильтрации. Галочка `"Фильтровать Float, если значения больше`" не влияет на фильтрацию данных и предназначена только для отображения значений типов данных Float в таблице.

		Если данных в сети очень много и они поступают быстрее, чем программа может обработать, нажмите на надпись `"В обработке`", чтобы продолжить обработку начиная с самого свежего пакета данных.

		Если число `"В обработке`" отрицательное - это значит, что принятый пакет был распознан как `"слипшийся`" и был разделён на несколько более маленьких.


		Если выделить строку в таблице или текст в текстовой области, то прокрутка, при поступлении новых пакетов, остановится.
		Чтобы возобновить прокрутку и видеть самые свежие данные, нажмите кнопку `"Продолжить прокрутку`".


		При нажатии правой кнопкой мыши на значение с типом данных в таблице, в контекстном меню станет доступен пункт меню `"Отрисовать график`".
		Этот график будет отображать значение выбранного типа начиная с выбранного байта из всех последующих пакетов данных такого же размера.
		А также, если выбрана контрольная сумма, будет ориентироваться на первые 3 байта в пакете, и если выбрана контрольная сумма Modbus, то ещё будет учитывать четвертую строку из столбца `"Description`".
	)"
	HelpGui.TextMap[HelpTV.Add("Типы данных",P1)]:="
	(
		В программе представленны следующие типы данных:

		DEC`t`t1 byte`tUnsigned
		WORD_10`t2 byte`tUnsigned
		WORD_01`t2 byte`tUnsigned
		INT_10`t`t2 byte`tSigned
		INT_01`t`t2 byte`tSigned
		DWORD_3210`t4 byte`tUnsigned
		DWORD_1032`t4 byte`tUnsigned
		DWORD_2301`t4 byte`tUnsigned
		DWORD_0123`t4 byte`tUnsigned
		DINT_3210`t4 byte`tSigned
		DINT_1032`t4 byte`tSigned
		DINT_2301`t4 byte`tSigned
		DINT_0123`t4 byte`tSigned
		Float_3210`t4 byte`tReal
		Float_1032`t4 byte`tReal
		Float_2301`t4 byte`tReal
		Float_0123`t4 byte`tReal


		Числа в конце типа данных обозначают последовательность байт.

		Например:
		В буфер пришли следующие данные в формате HEX (сверху в низ по таблице):
		`t0A 1B 2C 3D
		Если использовать тип данных с последовательностью:
		`t 3  2  1  0
		Это значит что `"0A`" будет старшим байтом, а `"3D`" младшим.
		`t0A 1B 2C 3D

		Для последовательности:
		`t 1  0  3  2
		Программа воспримет данные как (от старшего к младшему байту):
		`t2C 3D 0A 1B

		Аналогично для других последовательностей.
	)"
	HelpGui.TextMap[HelpTV.Add("Сохранение файла",P1)]:="
	(
		В программе предусмотренна возможность сохранить накопленные за время работы данные в файл, для последующего открытия и анализа данных, отрисовки графиков.

		Пункты меню в основном окне - сохраняют данные буфера COM-порта.

		Пункты меню в окне карты регистров - сохраняют структуру и параметры карты регистров, а также историю значений регистров на графиках.


		После открытия файла программа отключится от COM-порта, если он был подключен, в основном окне отобразится `"Файл открыт`".
	)"

	P2:=HelpTV.Add("Карта регистров Modbus")
	HelpGui.TextMap[P2]:="
	(
		Чтобы открыть "карту регистров" используйте один из следующих вариантов:
		
		`t1) В основном окне поставьте `"Добавить контрольную сумму:`" на `"Modbus RTU`" или `"Modbus RTU шаблон`". Появится кнопка `"Карта регистров`". Нажмите на неё.
		
		`t2) Если у вас есть сохраненный файл карты, выберите в меню `"Файл`"->`"Открыть карту регистров Modbus...`". Выберите файл актуальный для данной версии программы.
		
		Во втором случае откроется окно и загрузится сохраненная ранее карта, при этом программа отключится от COM-порта, если он был подключен, в основном окне отобразится `"Файл открыт`".
		Чтобы снова подключить COM-порт выберите пункт меню `"Связь`"->`"Подключить`" в окне карты или нажмите кнопку `"Подключить`" в основном окне.


		Выберите режим работы карты регистров в меню `"Режим`"->`"Сканирование/Мастер/Слейв`".
		В режимах Мастер/Слейв запустите работу в меню `"Связь`"->`"Пуск`".
		Обрабатываться будут только запросы с установленной галочкой.


		В любом из режимов будет сохраняться история значений в виде графика. Для каждого адреса - свой график.
		График доступен в меню `"Регисты`" или в контекстном меню таблицы.

		По умолчанию будут видны первые 5 графиков, включайте необходимые графики вручную в нижнем меню графика.


		Добавляйте новые или редактируйте существующие варианты запросов протокола Modbus с помощью меню `"Регисты`", либо с помощью контекстного меню в таблице.

		Для быстрого редактирования регистра - дважды кликните по нему в любом столбце, кроме столбцов `"Значение`".

		При двойном клике в столбце `"Значение`" отобразится окно `"Измененить значение`".
		В режимах `"Сканирование`" и `"Мастер`" изменение значения повлечет отправку его в порт по выбранному адресу и регистру.
		В режиме `"Слейв`" будет изменятся виртуальный буфер в самой программе.


		В окне добавления/редактирования с левой стороны указывается непосредственно запрос, а справа указывается элемент данных из этого запроса.
		
		Значения регистров в карте обновляются только при приёме в буфер пакета данных, содержащего значения регистров.
	)"
	HelpGui.TextMap[HelpTV.Add("Режим `"Сканирование`"",P2)]:="
	(
		В этом режиме программа будет собирать все варианты запросов протокола Modbus из буфера приёма порта и выводить в таблицу.
		
		При нахождении нового запроса, он добавится в таблицу в виде отдельных строк регистров по этому запросу (если запрошено несколько регистров).

		Изменяйте тип данных каждого из них, чтобы видеть нужные данные, с помощью контекстного меню или по двойному клику.

		При двойном клике по строке в столбце `"Значение`" отобразится окно `"Измененить значение`".
		Изменение значения повлечет отправку его в порт по выбранному адресу и регистру.
	)"
	HelpGui.TextMap[HelpTV.Add("Режим `"Мастер`"",P2)]:="
	(
		В этом режиме программа будет выполнять отправку запросов, для выбранных галочкой, и ожидать ответа от устройства.
		
		Задавайте таймаут ответа в меню `"Связь`"->`"Задать таймаут`".


		Запросы на запись отправляться не будут, даже если стоит галочка на обработку запроса.

		Вместо этого изменяйте значения регистров двойным кликом по нужной стоке в столбце `"Значение`".
	)"
	HelpGui.TextMap[HelpTV.Add("Режим `"Слейв`"",P2)]:="
	(
		В этом режиме программа будет отвечать на запросы поступающие в буфер, для выбранных галочкой, имитируя работу устройств.


		Задержка ответа программы может достигать больших значений. Т.к. написана на языке AutoHotKey.
		Учитывайте этот факт при работе с программой.
		Устанавливайте таймаут мастера сети не менее 500ms.
		Также при вызове оконных и контекстных меню программа полностью останавливает свою работу до пропадания этого меню.


		Для каждого отдельного адреса создается буфер в памяти программы.
		Этот буфер будет содержать данные, которые мастер сети будет записывать или читать.

		В окне изменения значения можно выбрать как будет меняться значение в буфере.
		Перед этим выберите нужный мастеру тип данных через редактирование запроса.

		При выборе:
		`t1) `"Новое значение`" - указанное значение запишется в буфер один раз.
		`t2) `"Постоянное значение`" - указанное значение будет зафиксированно в буфере и не изменится, если мастер сети запишет в этот регистр другие данные.
		`t3) `"Генерировать сигнал`" - при каждом запросе от мастера сети, буфер примет новое значение в соответствии с указанными параметрами генерации сигнала.


		Параметры генератора у которых указан диапазон значений, `"от`" и `"до`", будут изменяться в этих пределах случайным образом в конце каждого периода. Укажите одинаковое значение для `"от`" и `"до`", чтобы значение было фиксированным.
		
		Параметр `"Добавить шум`" добавляет к сигналу случайное значение в пределах указанной величины (от отрицательного предела до положительного) при каждом запросе от мастера.

		Если у вас устройство, которое не умеет читать два регистра одним запросом, но при этом читает отдельно два регистра, и использует их как DINT или Float. И необходимо задать генератор для этого `"разделенного Float`" - добавьте вручную регистр, начинающийся с первого, нужного программе, но укажите количество регистров равное двум, затем задайте генератор для этого запроса.

		Например:
		`tУстройство читает 4й и 5й регистры по одному за раз.
		`tДобавьте чтение регистров начиная с 4, количество 2.
		`tИ задайте генератор.
		Значение для добавленного запроса отображаться не будет, но генератор подставит значения в память для 4го и 5го регистров.
	)" ; "
	
	HelpGui.TextMap[0]:=HelpGui.AddEdit("x+10 w500 hp ReadOnly")
	HelpGui.Opt("+MinSize")
}
HelpGuiShow(*)
{
	HelpGui.Show()
}
GetHelp(oCtrl,IDItem)
{
	static prevID:=0
	oGui:=oCtrl.GUI
	if !oGui.HasOwnProp("TextMap")
		return
	HelpTV.Modify(prevID, "-Bold")
	HelpTV.Modify(IDItem, "+Bold")
	View:=oGui.TextMap[0]
	if oGui.TextMap.Has(IDItem)
		View.Value:=oGui.TextMap[IDItem]
	prevID:=IDItem
}

