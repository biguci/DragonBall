local zhanjiItemLayout = nil;

local winId;
local faileId;

local winBgId;
local faileBgId;
local rootNode;
local wdh_zhanji_list;

function init()
	local rootNode = this:getLayout();
	wdh_zhanji_list = _G.CTypeCast:findListView(rootNode, "wdh_zhanji_list");

	local layer = _G.UIManager():getUIViewByName("Item_hongchoujun_zhanji"):getLayout():findChildByName("layout");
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
		wdh_zhanji_list:removeAllItems();
		this:close();
	end
end

function initData(_jsonString)
	_G.print("=============hongchoujun zhanji loadJson=============");
	if(_jsonString == nil) then
		return;
	end

	_G.print("jsonString:" .. _jsonString);

	wdh_zhanji_list:removeAllItems();

	--local content = _G.cjson.decode(_jsonString);  --ERROR
	if(_jsonString ~= "") then
		local logs = _G.split(_jsonString, ";");
		for k, v in _G.pairs(logs) do 
			local tab = _G.split(v, "#");
			_G.print("tab[1]:" .. tab[1]);
			local win = _G.tonumber(tab[1]);
			local attacker = tab[2];
			local defender = tab[3];

			local str = "";
			local iconId;
			local bgId;
			if(win > 0) then
				iconId = winId;
				bgId = winBgId;
				str = "#fdf8bf"..attacker.."#ffcc00" .. _G.TextManager():getText2("hcj_txt7",defender); 
			else
				iconId = faileId;
				bgId = faileBgId;
				str = "#fdf8bf"..attacker.."#ffcc00" .. _G.TextManager():getText2("hcj_txt8",defender); 
			end

			local newLayout = zhanjiItemLayout:clone();
			local hcj_result = _G.CTypeCast:findImageView(newLayout, "hcj_result");
			local hcj_bg = _G.CTypeCast:findImageView(newLayout, "hcj_bg");
			local hcj_text = _G.CTypeCast:findText(newLayout, "hcj_text");
			local richText = _G.RichText:create(hcj_text);

			hcj_result:loadTexture(iconId);
			hcj_bg:loadTexture(bgId);
			richText:setString(str);

			wdh_zhanji_list:pushBackCustomItem(newLayout); 
		end
	end

	this:show();
end

