local zhanjiItemLayout = nil;

local winId;
local faileId;

local winBgId;
local faileBgId;

function init()
	local layer = _G.UIManager():getUIViewByName("item_hongchoujun_zhanji"):getLayout():findChildByName("layout");
	zhanjiItemLayout = _G.CTypeCast:cast_Layout(layer);

	winId = 8122;
	faileId = 8123;

	winBgId = 10063;
	faileBgId = 10136;
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if(_ue == _G.UE_SHOW) then
		local jsonString = _arg0;
		initData(jsonString);
	elseif(_ue == _G.UE_HIDE) then
		this:hide();
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if(name == "hcj_close") then
		this:hide();
	end
end

function initData(_jsonString)
	_G.print("=============hongchoujun zhanji loadJson=============");
	if(_jsonString == nil) then
		return;
	end

	if(_G.Common:isEmpty(_jsonString)) then
		return;
	end

	_G.print("jsonString:" .. _jsonString);

	wdh_zhanji_list:removeAllItems();

	local content = _G.cjson.decode(_jsonString);
	local logs = _G.spilt(_jsonString, ";");
	for k, v in _G.pairs(logs) do 
		local tab = _G.spilt(v, "#");
		local win = tab[1];
		local attacker = tab[2];
		local defender = tab[3];

		local str = "";
		local iconId;
		local bgId;
		if(win > 0) then
			iconId = winId;
			bgId = winBgId;
			str = "#fdf8bf"..attacker.."#ffcc00 vs #fdf8bf"..defender.." #ffcc00phát động thách đấu, #00ff00thách đấu thắng lợi!";
		else
			iconId = faileId;
			bgId = faileBgId;
			str = "#fdf8bf"..attacker.."#ffcc00 vs #fdf8bf"..defender.." #ffcc00phát động thách đấu, #00ff00thách đấu thất bại!";
		end

		local newLayout = zhanjiItemLayout:clone();
		local hcj_icon = newLayout:findImageView("hcj_icon");
		local hcj_bg = newLayout:findImageView("hcj_bg");
		local hcj_text = newLayout:findText("hcj_text");
		local richText = _G.RichText:create(hcj_text);

		hcj_icon:loadTexture(iconId);
		hcj_bg:loadTexture(hcj_bg);
		richText:setString(str);

		wdh_zhanji_list:pushBackCustomItem(newLayout); 
	end

	this:show();
end

