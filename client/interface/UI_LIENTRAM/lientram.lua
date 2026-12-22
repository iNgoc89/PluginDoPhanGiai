------ Lien tram (09/12/2026) ------
-- Bieu tuong "Lien tram N" ngay duoi ban do nho khi dang trong chien truong (Tong Kim), giong hinh nguoi dung gui.
-- So lien tram: server ghi vao bien nhiem vu 2001/99 (bot_battle.lua K:ShowBattleInfo), roi tran / tu tran -> 0.
-- Vi tri: dong "UI_LIENTRAM=x,y" trong \ui\001c\wndconfig.ini (moi bo layouts co 1 dong); thieu thi tinh theo UI_TASKTRACK.
Ui.UI_LIENTRAM			= "UI_LIENTRAM";

local uiLienTram		= Ui.tbWnd[Ui.UI_LIENTRAM] or {};
uiLienTram.UIGROUP		= Ui.UI_LIENTRAM;
Ui.tbWnd[Ui.UI_LIENTRAM] = uiLienTram;

uiLienTram.WND_MAIN		= "Main";

uiLienTram.TASK_GROUP	= 2001;
uiLienTram.TASK_ID		= 99;

Ui:RegisterNewUiWindow("UI_LIENTRAM", "lientram", {"a", 615, 218}, {"b", 839, 212}, {"c", 1095, 212});

-- doc vi tri tu wndconfig.ini cua bo giao dien dang dung
-- (che do giao dien a/b/c lay tu GetUiMode(): 1024x768 = "b" -> \ui\001b\wndconfig.ini)
function uiLienTram:DocViTri()
	local okM, szMode = pcall(GetUiMode);
	if not okM or (szMode ~= "a" and szMode ~= "b" and szMode ~= "c") then szMode = "c"; end
	local okF, szData = pcall(KFile.ReadTxtFile, "\\ui\\001" .. szMode .. "\\wndconfig.ini");
	if (not okF or type(szData) ~= "string") and szMode ~= "c" then
		okF, szData = pcall(KFile.ReadTxtFile, "\\ui\\001c\\wndconfig.ini");
	end
	if not okF or type(szData) ~= "string" then return nil; end
	local _, _, x, y = string.find(szData, "UI_LIENTRAM%s*=%s*(%-?%d+)%s*,%s*(%-?%d+)");
	if x then return tonumber(x), tonumber(y); end
	local _, _, tx = string.find(szData, "UI_TASKTRACK%s*=%s*(%-?%d+)%s*,");
	if tx then return tonumber(tx) + 103, 212; end   -- 1280x720: tasktrack 992 -> 1095
	return nil;
end

function uiLienTram:OnEnterGame()
	if not self.nX then
		self.nX, self.nY = self:DocViTri();
	end
	if not self.bTimer then
		self.bTimer = 1;
		Ui.tbLogic.tbTimer:Register(Env.GAME_FPS / 3, function() uiLienTram:OnTimer(); end);
	end
	UiManager:OpenWindow(self.UIGROUP);
	self.nShown = -1;
	self:OnTimer();
end

-- anh thu phap: lientram_chu.spr (chu "Lien tram") + lientram_so.spr (10 khung so 0..9, o 52x57, can giua)
uiLienTram.IMG_CHU		= "ImgChu";
uiLienTram.IMG_NEN		= "ImgNen";
uiLienTram.IMG_SO		= { "ImgSo1", "ImgSo2", "ImgSo3" };
uiLienTram.RONG_SO		= { [0] = 46, 36, 46, 52, 46, 50, 45, 46, 49, 45 };   -- do rong that cua tung so
uiLienTram.O_SO			= 52;
uiLienTram.RONG_CHU		= 172;
uiLienTram.KHUNG_DAU	= 0;     -- khung dau tien cua SPR la 0

function uiLienTram:An()
	Wnd_Hide(self.UIGROUP, self.WND_MAIN);
end

function uiLienTram:OnOpen()
	self:An();
end

function uiLienTram:OnTimer()
	local okT, n = pcall(me.GetTask, self.TASK_GROUP, self.TASK_ID);
	n = (okT and tonumber(n)) or 0;
	if n > 999 then n = 999; end
	if n == self.nShown then return; end
	self.nShown = n;
	if n <= 0 then
		self:An();
		return;
	end
	-- do rong noi dung (chu + so xep sat), canh phai trong khung Main 330x72; vet nen 320 rong neo theo mep phai
	local szSo = tostring(n);
	local nNoiDung = self.RONG_CHU + 2;
	for i = 1, string.len(szSo) do
		nNoiDung = nNoiDung + self.RONG_SO[tonumber(string.sub(szSo, i, i))] - 12;
	end
	nNoiDung = nNoiDung + 12;
	local ox = math.max(0, 320 - 14 - nNoiDung);
	Wnd_SetPos(self.UIGROUP, self.IMG_NEN, 0, 0);
	Wnd_SetPos(self.UIGROUP, self.IMG_CHU, ox, 14);
	local x = ox + self.RONG_CHU + 2;
	for i = 1, 3 do
		local szCtl = self.IMG_SO[i];
		local d = tonumber(string.sub(szSo, i, i));
		if d then
			local w = self.RONG_SO[d];
			Img_SetFrame(self.UIGROUP, szCtl, d + self.KHUNG_DAU);
			Wnd_SetPos(self.UIGROUP, szCtl, x - math.floor((self.O_SO - w) / 2), 6);
			Wnd_Show(self.UIGROUP, szCtl);
			x = x + w - 12;
		else
			Wnd_Hide(self.UIGROUP, szCtl);
		end
	end
	if self.nX then
		-- mep phai khung = mep phai ban do nho (nX + 175 o 1280x720)
		Wnd_SetPos(self.UIGROUP, self.WND_MAIN, self.nX + 180 - 330, self.nY - 8);
	end
	Wnd_Show(self.UIGROUP, self.WND_MAIN);
end
function uiLienTram:_Init()
	self.EnterGame_bak = self.EnterGame_bak or Ui.EnterGame;
	function Ui:EnterGame()
		uiLienTram.EnterGame_bak(Ui);
		pcall(uiLienTram.OnEnterGame, uiLienTram);
	end
	print("LienTram Loaded!");
end

uiLienTram:_Init();
