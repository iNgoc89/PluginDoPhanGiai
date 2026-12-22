----------------------------------------------------------------------
-- Sửa vị trí plugin (KTSuaViTri)
-- Ở chế độ giao diện gốc "a" (800x600) và "b" (1024x768), một số plugin của
-- bộ cài ghi cứng vị trí theo màn 1280 nên nằm ngoài màn hình. Plugin này
-- định kỳ kéo các cửa sổ đó vào sát mép phải màn hình. Không sửa file nào khác.
-- Chế độ "c" (KTRes tự đổi kích thước) thì không làm gì.
----------------------------------------------------------------------

local tbFix = Ui.tbKTSuaViTri or {};
Ui.tbKTSuaViTri = tbFix;

tbFix.tbScreen = {
	a = { 800, 600 },
	b = { 1024, 768 },
};

-- Các cửa sổ cần giữ trong màn hình: { tên nhóm UI, tên khung chính }
tbFix.tbWindows = {
	{ "UI_TOOL", "Main" },
};

tbFix.MARGIN = 0;     -- cách mép phải bao nhiêu điểm ảnh
tbFix.INTERVAL = 2;   -- giây giữa hai lần kiểm tra

function tbFix:FixOne(szGroup, szMain, nScrW, nScrH)
	if (UiManager:WindowVisible(szGroup) ~= 1) then
		return;
	end
	local nX, nY = Wnd_GetPos(szGroup, szMain);
	local nW, nH = Wnd_GetSize(szGroup, szMain);
	if (not nX or not nW) then
		return;
	end
	local nNewX = math.min(nX, nScrW - nW - self.MARGIN);
	local nNewY = math.min(nY, nScrH - nH);
	if (nNewX < 0) then nNewX = 0; end
	if (nNewY < 0) then nNewY = 0; end
	if (nNewX ~= nX or nNewY ~= nY) then
		Wnd_SetPos(szGroup, szMain, nNewX, nNewY);
	end
end

function tbFix:OnTimer()
	local tbScr = self.tbScreen[GetUiMode()];
	if (not tbScr) then
		return;   -- chế độ "c": để nguyên
	end
	for _, tbW in ipairs(self.tbWindows) do
		pcall(self.FixOne, self, tbW[1], tbW[2], tbScr[1], tbScr[2]);
	end
end

function tbFix:Start()
	if (self.nTimerId) then
		pcall(Ui.tbLogic.tbTimer.Close, Ui.tbLogic.tbTimer, self.nTimerId);
		self.nTimerId = nil;
	end
	local function fnTimer()
		tbFix:OnTimer();
	end
	self.nTimerId = Ui.tbLogic.tbTimer:Register(self.INTERVAL * Env.GAME_FPS, fnTimer);
	tbFix:OnTimer();
end

-- Màn chọn nhân vật 1024x768 được sửa bằng file bố cục riêng
-- ui\001b\window\selplayer.ini và ui\001b\wndconfig.ini (không cần code ở đây).

function tbFix:_Init()
	self.EnterGame_bak = self.EnterGame_bak or Ui.EnterGame;
	function Ui:EnterGame()
		tbFix.EnterGame_bak(Ui);
		tbFix:Start();
	end
end

tbFix:_Init();
