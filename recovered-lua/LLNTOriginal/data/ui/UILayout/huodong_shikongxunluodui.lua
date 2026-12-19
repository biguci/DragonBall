local taskXianqingLayout = nil;
local attXianqingLayout = nil;
local mAttXianqingShow = false;
local LastitemLayout = nil; --保存上一次触摸的itemLayout,用了点击下一个item时候，重新回复位置
local offset =30; --点击itemLayout时候偏移多少

local mAction; --渐入 渐出动画
local mBianqiangShow = false;
local originPos = {}; --任务列表原来的位置
local tasklist= {};
local selectRoleBtnList = {}; --选择英雄按钮的table表

local taskInfoList = {}; --服务器下发数据
local rmbRefreshRmb = nil;
local oneKeyRefreshRmb = nil; --一键刷新
local taskCount= nil; --当日剩余任务书
local allCount = nil; --当日总任务次数
local Rmb = nil;
--local nameUpId = 0; --当前任务ID
local curIndex = 1; --当前任务

local Panel_Spine = {}; --当前任务派遣任务的spine动画
local Panel_BtnAddHero = {}; --当前任务派遣任务的按钮
local Button_start = nil; --开始派遣任务
local tujian_zhanli_text = nil; --推荐战力

local taskAwardList = {}; --任务奖励列表

local etrAttAwards = {}; -- 额外属性奖励
local positionAttList ={}; --每个位置累加的属性
local curPosIndex = 0; --当前属性加成位置
local onLoadPositionAttList = {}; --服务器下发的每个位置累加的属性

local task_jb_icon_bg = nil; --羁绊英雄底框
local task_jb_icon = nil;  --羁绊英雄头像
local task_cgl =nil; --成功率
local task_time =nil; --任务时长
local main_LoadingBar = nil; --进度条
local roleIcon = {} --spine动画
local uuid = nil;
local zhujiemian_diamondText = nil; --钻石数量

local goBtnList ={};  -- 执行任务
local attBtnList = {}; -- 属性位置按钮
local attBtnBg = {}; -- 属性位置按钮
local lastIndex = 0; --上一个点击的任务
local starList = {}; -- 任务星级
local taskCenter_des; --任务描述

local today_left_time_des;
local today_left_time_value;

local useRmb; --玩家累计消费钻石
local mustOutRmb; --必出7星消费额

local leijichognzhi_txt; --累计花费
local wishingProcess; --累计花费数量/必出7星消费额
local huafeiCount_txt; --累计花费数量/必出7星消费额

local one_refreshDes_txt;--一键刷新

local left_next_TimeReflsh;  --距离下次刷新剩余时间
local nd_rmb1_txt;
local nd_rmb2_txt;
local tips_shangzheng_layouts;
local tips_shangzheng_txt;

local lingqujianli_txt;

 
function init()
   _G.print("init+++++++++++++++++++++++++++++");
   	--if curIndex>-1 then
	--	return;
	--end
    --curIndex = 1;
	lastIndex = 0;
	local rootNode = this:getLayout(); 
	--local layer = _G.UIManager():getUIViewByName("Item_shikongxunluodui"):getLayout():findChildByName("itemLayout");
	--taskItemLayout = _G.CTypeCast:cast_Layout(layer);
	curPosIndex = 1;
	--任务详情
	taskXianqingLayout = _G.CTypeCast:findLayout(rootNode, "Panel_bottom");
	taskXianqingLayout:setVisible(false);
	removeTable(Panel_BtnAddHero)
	for i=1,3 do
	  --local Panel_Spine1 = _G.CTypeCast:findLayout(rootNode, "Panel_Spine_"..i);
	  --Panel_Spine[i] = Panel_Spine1;
	  --Panel_Spine[i]:setVisible(false);
	  --roleIcon1 = _G.CTypeCast:findImageView(rootNode, "roleIcon_"..i);
	  --roleIcon[i]= roleIcon1;
	  local tempTable = {};
	  tempTable.memberSelectBox = _G.CTypeCast:findImageView(rootNode, "memberSelectBox_"..i);
	  tempTable.materialBackground = _G.CTypeCast:findImageView(rootNode, "materialBackground"..i);
	  tempTable.materialPhoto =  _G.CTypeCast:findImageView(rootNode, "materialPhoto"..i);
	  tempTable.materialKuang = _G.CTypeCast:findImageView(rootNode, "materialKuang"..i);
	  tempTable.selectRoleBtn = _G.CTypeCast:findButton(rootNode, "selectRoleBtn_"..i);
	  tempTable.nothingIcon= _G.CTypeCast:findImageView(rootNode, "nothingIcon"..i);
	  _G.table.insert(Panel_BtnAddHero,tempTable);
	  
	end
	
	
      tujian_zhanli_text = _G.CTypeCast:findText(rootNode, "tujian_zhanli_text");--推荐战力
	  removeTable(taskAwardList);
	  taskAwardList = {}; --奖励列表
	  for i=1,3 do
	     taskAwardList[i] = {};
	     taskAwardList[i][0] = _G.CTypeCast:findImageView(rootNode, "task_jl_bg_"..i);  --任务奖励底板
		 taskAwardList[i][1] = _G.CTypeCast:findImageView(rootNode, "task_jl_icon_"..i); --奖励底框
		 taskAwardList[i][2] = _G.CTypeCast:findImageView(rootNode, "task_jl_border_"..i); --奖励图标
		 taskAwardList[i][3] = _G.CTypeCast:findTextBMFont(rootNode, "task_ji_Count_"..i);  --奖励数量
		 taskAwardList[i][4] = _G.CTypeCast:findLayout(rootNode, "awards_"..i);
		 taskAwardList[i][4]:setVisible(false);
		   
      end	  
      removeTable(etrAttAwards);
	  etrAttAwards ={}; --额外属性加成
	  etrAttAwards[1] = _G.CTypeCast:findText(rootNode, "task_jl_des"); -- “额外奖励”
      etrAttAwards[2] = _G.CTypeCast:findImageView(rootNode, "task_jl_icon2"); --额外奖励图标
	  etrAttAwards[3] = _G.CTypeCast:findText(rootNode, "task_jl");
	  etrAttAwards[4] = _G.CTypeCast:findLayout(rootNode, "Panel_Etr_awards");
	  local tembText  = _G.CTypeCast:findText(rootNode, "jl_task_des");
	  etrAttAwards[5] = _G.RichText:create(tembText);
	  

	
	
	task_jb_icon_bg =  _G.CTypeCast:findImageView(rootNode, "task_jb_icon_bg"); --羁绊英雄
	task_jb_icon = _G.CTypeCast:findImageView(rootNode, "task_jb_icon");
	
	task_cgl = _G.CTypeCast:findText(rootNode, "task_cgl"); --成功率
	
	
	task_time = _G.CTypeCast:findText(rootNode, "task_time"); --任务时长
	main_LoadingBar = _G.CTypeCast:findLoadingBar(rootNode, "LoadingBar_5")
	
	taskXianqingLayout:setVisible(false);
	--属性详情
	attXianqingLayout = _G.CTypeCast:findLayout(rootNode, "Panel_xianqing");
	attXianqingLayout:setVisible(false);
	removeTable(positionAttList);
	for i=1,9 do
	   _G.print("i========="..i);
	   positionAttList[i]={};                                     
	   positionAttList[i][0]= _G.CTypeCast:findText(rootNode, "jiaCheng_AttName_"..i);  --属性名称
	   positionAttList[i][1]= _G.CTypeCast:findText(rootNode, "jiaCheng_AttVale_"..i);  --属性值
	   positionAttList[i][2]= _G.CTypeCast:findLayout(rootNode, "Panel_Att_XingQing_"..i); --属性面板
	   positionAttList[i][1]:setString("0");
	   
	end
	
	
   --task_list_bg = _G.CTypeCast:findText(rootNode, "task_list_bg1")
    removeTable(tasklist);
	for i=1,4 do  --读取左边的任务列表控件
      _G.print("i===================="..i);
	  local taskPanel = "taskPanel_"..i;
	  local task_list_bg = "task_list_bg"..i;
	  local task_list_icon_bg ="task_list_icon_bg"..i;
	  local task_list_icon = "task_list_icon"..i;
	  local task_list_des1 ="task_list_des1_"..i;
	  local task_list_des2 = "task_list_des2_"..i;
	  local TaskList_State_Panel1 = "TaskList_State_Panel_"..i;
	  local task_list_result = "task_list_result"..i;
	  --local LoadingBar1 = "LoadingBar_"..i;
	  --local LoadingBar_Text1 = "LoadingBar_Text_"..i; 
	   --_G.print("itask_list_bgi"..task_list_bg);
	  local taskPanel = _G.CTypeCast:findLayout(rootNode, taskPanel);
	  local task_list_bg = _G.CTypeCast:findImageView(rootNode, task_list_bg);
	  local task_list_icon_bg = _G.CTypeCast:findImageView(rootNode, task_list_icon_bg);
	  local task_list_icon = _G.CTypeCast:findImageView(rootNode, task_list_icon);
	  local task_list_des1 = _G.CTypeCast:findText(rootNode, task_list_des1);
	  local task_list_des2= _G.CTypeCast:findText(rootNode, task_list_des2);
	  local TaskList_State_Panel = _G.CTypeCast:findLayout(rootNode, TaskList_State_Panel1);
	  local task_list_result = _G.CTypeCast:findImageView(rootNode, task_list_result);
	  --local LoadingBar = _G.CTypeCast:findLoadingBar(rootNode, LoadingBar1); --进度条
	  --local LoadingBar_Text =  _G.CTypeCast:findText(rootNode, LoadingBar_Text1); --进度条文本
	  --LoadingBar:setPercent(0);
	  --插入到一个任务表中
	  local tembTable = {};
	  tembTable.taskPanel = taskPanel;
	  tembTable.task_list_bg =  task_list_bg;
	  tembTable.task_list_icon_bg = task_list_icon_bg;
	  tembTable.task_list_icon = task_list_icon;
	  tembTable.task_list_des1 = task_list_des1;
	  tembTable.task_list_des2 = task_list_des2;
	  tembTable.taskList_State_Panel = TaskList_State_Panel;
	  tembTable.task_list_result = task_list_result;
	  --tembTable.LoadingBar = LoadingBar;
	  --tembTable.LoadingBar_Text = LoadingBar_Text;
	  _G.table.insert(tasklist,tembTable);
	end
	--遍历任务表测试下
	  --tasklist[1].task_list_des1:setString("hello world");
	  --tasklist[4].task_list_des1:setString("hello world");

    local action = this:getActionTimeline();
	mAction = action:clone();
	taskXianqingLayout:runAction(mAction);
	_G.print("+++++++++++tasklist:"..#tasklist);
	for i=1,#tasklist do -- 把原来的任务列表的x,y保存到table表originPos
        local tembTable = {};
		tembTable.x = tasklist[i].taskPanel:getPosition().x;
		tembTable.y = tasklist[i].taskPanel:getPosition().y;
		_G.table.insert(originPos,tembTable);
	end
	
	removeTable(goBtnList);
	goBtnList = {}; --执行任务
	goBtnList[1] = _G.CTypeCast:findLayout(rootNode, "Panel_start"); 
	goBtnList[2] = _G.CTypeCast:findButton(rootNode, "btn_zhixing");      --执行  
    goBtnList[3] = _G.CTypeCast:findButton(rootNode, "btn_lizhijixing");  --立即执行
	goBtnList[4] = _G.CTypeCast:findButton(rootNode, "btn_lingqujianli");  --领取奖励
	goBtnList[5] = _G.CTypeCast:findImageView(rootNode, "btn_renwushibai_img");  --任务失败
	
	
    uuid = _G.UserManager():getUuid();
	zhujiemian_diamondText = _G.CTypeCast:findText(rootNode, "zhujiemian_diamond");
	local tuijianzhangli = _G.CTypeCast:findText(rootNode, "tujian_zhanli_des"); --推荐战力
	local task_jb =  _G.CTypeCast:findText(rootNode, "task_jb"); --羁绊  
    local task_jl_icon1_des =  _G.CTypeCast:findText(rootNode, "task_jl_icon1_des"); --奖励	
	local task_jl_des =  _G.CTypeCast:findText(rootNode, "task_jl_des"); --额外奖励
	local task_chenggonlv =  _G.CTypeCast:findText(rootNode, "task_chenggonlv"); --成功率
	local task_times =  _G.CTypeCast:findText(rootNode, "task_times"); --任务时长
	local task_xiangqing_des =  _G.CTypeCast:findText(rootNode, "task_xiangqing_des"); --任务
	local att_shuxingjiacheng =  _G.CTypeCast:findText(rootNode, "task_xiangqing_des"); --属性加成
	
	tuijianzhangli:setString(_G.TextManager():getText("st_secret_zhanli"));
	task_jb:setString(_G.TextManager():getText("st_secret_jiban"));
	task_jl_icon1_des:setString(_G.TextManager():getText("st_secret_jiangli"));
	task_jl_des:setString(_G.TextManager():getText("st_secret_ewaijiangli"));
	task_chenggonlv:setString(_G.TextManager():getText("st_secret_chenggonglv"));
	task_times:setString(_G.TextManager():getText("st_secret_shichang"));
	task_xiangqing_des:setString(_G.TextManager():getText("st_secret_task"));
	
	attBtnList = {};
	attBtnBg = {};
	for i=1, 5 do
	  attBtnList[i] =_G.CTypeCast:findLayout(rootNode, "Panel_att"..i); 
	  attBtnBg[i] = _G.CTypeCast:findButton(rootNode, "positionBtn_"..i);  
	end
    
	removeTable(starList);
	starList = {}; --执行任务
    for i=1, 7 do
	   starList[i] = _G.CTypeCast:findImageView(rootNode, "start_"..i);
	end
	
	taskCenter_des = _G.CTypeCast:findText(rootNode, "taskCenter_des"); --任务描述
	taskCenter_des = _G.RichText:create(taskCenter_des);
	
	today_left_time_des = _G.CTypeCast:findText(rootNode, "today_left_time_des");
	today_left_time_value = _G.CTypeCast:findText(rootNode, "today_left_time_value");
	today_left_time_des:setString(_G.TextManager():getText("st_secret_shengyurenwu"));
	
    leijichognzhi_txt = _G.CTypeCast:findText(rootNode, "leijichognzhi_des");
    wishingProcess  = _G.CTypeCast:findLoadingBar(rootNode, "wishingProcess")
    huafeiCount_txt = _G.CTypeCast:findText(rootNode, "huafeiCount_value");
	leijichognzhi_txt:setString(_G.TextManager():getText("st_secret_leiji"));

	one_refreshDes_txt = _G.CTypeCast:findText(rootNode, "one_refreshDes");
	one_refreshDes_txt:setString(_G.TextManager():getText("st_secret_yijianshuaxin"));
	
	local shuaxinBtn = _G.CTypeCast:findLayout(rootNode,"shuaxinBtn");
	shuaxinBtn:setScale(0.8);
	local yijianshuaxinBtn = _G.CTypeCast:findLayout(rootNode,"yijianshuaxinBtn");
	yijianshuaxinBtn:setScale(0.8);
	
	nd_rmb1_txt = _G.CTypeCast:findText(rootNode, "nd_rmb1");
    nd_rmb2_txt = _G.CTypeCast:findText(rootNode, "nd_rmb2");
	
	tips_shangzheng_layouts =  _G.CTypeCast:findLayout(rootNode,"tips_shangzheng");
	tips_shangzheng_txt = _G.CTypeCast:findText(rootNode, "tips_shangzheng_txt");
	tips_shangzheng_txt:setString(_G.TextManager():getText("st_secret_shangzhengtishi"));
	
	lingqujianli_txt = _G.CTypeCast:findText(rootNode, "lingqujianli_txt");
	lingqujianli_txt:setString(_G.TextManager():getText("st_secret_lingqu"));

	
	resetOriginPos(); --重置任务列表的位置
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		_G.sendC2SCmd("universeTask:openUi:"..uuid)	
		--_G.sendC2SCmd("universeTask:seeAttAddition:"..uuid); --下发任务得到的累加属性
	elseif _ue == _G.UE_HIDE then
		--_G.SuperTools():removeAllCountDown(this:getName());
		this:hide();
	elseif _ue == _G.UE_UPDATE_DATA then
		--刷新任务
		local uuid = _G.UserManager():getUuid();
		 _G.sendC2SCmd("universeTask:getTime:"..uuid);
	end

end

function onLoadJson(_result, _jsonString)
	if (_jsonString == nil) then
		return
	end
	
	_G.print("onLoadJson=".._jsonString)
	--_G.SuperTools():debug("YYTAG-shikongxunluodui: ".._jsonString)
	local content = _G.cjson.decode(_jsonString)
	local DataType = _G.tonumber(content["type"]) --0:任务信息 1:成功率
	if  DataType==0 then  --0:任务信息
	   removeTable(taskInfoList); --清空下
	   Rmb = _G.tonumber(content["Rmb"])   --RMB是玩家拥有钻石数
	   rmbRefreshRmb  = _G.tonumber(content["rmbRefresh"])  --当次刷新任务的钻石数   如果下发-1，说明刷新次数用完了或没次数刷新
	   oneKeyRefreshRmb  = _G.tonumber(content["oneKeyRefreshRmb"])  --当次刷新任务的钻石数   如果下发-1，说明刷新次数用完了或没次数刷新
	   useRmb = _G.tonumber(content["useRmb"])
	   mustOutRmb = _G.tonumber(content["mustOut7Rmb"])
	   taskCount= _G.tonumber(content["taskCount"])  
       allCount = _G.tonumber(content["allCount"])
	   left_next_TimeReflsh = _G.tonumber(content["surplusTime"]); --距离下次刷新时间
       _G.print("++++++++++++++refleshAtTime_animation1=="..left_next_TimeReflsh);
	   refleshAtTime();
	   local drawInfoLists = content["taskInfoList"]
	      for k,v in _G.pairs(drawInfoLists) do --遍历数组
	          _G.print("k====="..k);
			   local tembTable = {};
               tembTable.nameUp   = v["nameUp"] ;    --任务名称上半部分
			   tembTable.nameUpId = v["nameUpId"];   --任务名称上半部分ID                 
               tembTable.nameDown = v["nameDown"];   --任务名称下半部分
			   tembTable.nameDownId = v["nameDownId"]; --任务名称下半部分ID
			   tembTable.taskLv   = v["taskLv"] ;     --任务星级
			   tembTable.heroId   = v["heroId"] ;     --任务羁绊英雄id
			   tembTable.taskPower= v["taskPower"] ;  --任务推荐战力
			   tembTable.taskState= v["taskState"] ;  --任务状态  -1未执行  0正在执行（任务中） 1任务完成 2任务失败
			   if _G.tonumber(v["taskState"])== 0 then
			      tembTable.rmbFinish  = v["rmbFinish"]; --执行状态才有
			   end
			   tembTable.consumeTime = v["consumeTime"]  ;   --剩余任务时长（毫秒数）
			   tembTable.taskTime = v["taskTime"]  ;  --总任务时长（毫秒数）
			   tembTable.isHaveAtt = v["isHaveAtt"];  --是否有属性奖励   1有   0没有 
			   if _G.tonumber(v["isHaveAtt"]) ==1 then --1有
			          tembTable.attSuccess = v["attSuccess"];  --//获得属性奖励概率
			          tembTable.taskAttType = v["taskAttType"]; --//属性类型 攻击防御这类的
			          tembTable.attType = v["attValueType"]; --//属性值类型（0：随机属性  1：固定属性）
			       if _G.tonumber(v["attValueType"])==0 then  
				      tembTable.taskAttMinValue =v["taskAttMinValue"];  --//最小属性值
					  tembTable.taskAttMaxValue =v["taskAttMaxValue"];  --//最大属性值
					else
                      tembTable.taskAttValue = v["taskAttValue"]; --固定属性值					
				   end                            
			   end
			   tembTable.taskSuccess=v["taskSuccess"]; --成功率
			   tembTable.heros =v["heros"]; --当前任务派遣的英雄
			   tembTable.timeRatio =v["timeRatio"] ; --剩余时间/任务时长    比例
			   tembTable.taskCenter =v["taskCenter"];
			   
			   -- "heros":[
               --"2548296100150004394",
               -- "2548296100150004394",
               -- "2548296100150004394"
               -- ]
			   
			   --_G.print("onloadData="..onloadData[1].awards[1].v);
	           --_G.print("onloadData="..onloadData[2].awards[2].v);
			    
				--"awards":[
                --{
                --    "t":0,
                --    "v":40001
                --},
                --{
                --    "t":1,
                --    "v":101
                --}
               --]
			   
			   tembTable.awards = v["awards"];
               _G.table.insert(taskInfoList,tembTable);				   
	     end
	elseif DataType==1 then  --1:成功率
	      local drawInfoLists = content["taskInfo"];
		   for k,v in _G.pairs(drawInfoLists) do --遍历数组
			   for k1,v1 in _G.pairs(taskInfoList) do  --更新每个任务的派遣英雄ID和成功率
			       if v["nameUpId"] == v1["nameUpId"] then 
				      v1["heros"] = v["goIntoHeros"];   --派遣英雄ID
					  v1["taskSuccess"] =v["success"];  --成功率
					  if _G.tonumber(v["isAtt"])==1 then
					    v1["attSuccess"] = v["attSuccess"];
					  end
					  
				   end 
			   end
			   
		   end
		   
    elseif DataType == 2 then --下发累加的属性加成
	       local drawInfoLists = content["attInfoList"];
		   for k,v in _G.pairs(drawInfoLists) do
		        local tembIndex= v["position"]+1;   --v["position"]= 0~9
				_G.print("position == "..tembIndex);
                onLoadPositionAttList[tembIndex] ={};
                onLoadPositionAttList[tembIndex][0] = v["position"];
                onLoadPositionAttList[tembIndex][1] = v["attInfo"];	
                onLoadPositionAttList[tembIndex][2] = v["attsize"];	 --全部的属性类型				
		   end
		    refreshAttAddView();--刷新属性面板
		    
	elseif DataType==3 then
	       local drawInfoLists = content["taskInfoList"];
		   for k,v in _G.pairs(drawInfoLists) do --遍历数组
		       for k1,v1 in _G.pairs(taskInfoList) do  --
			       if v["nameUpId"] == v1["nameUpId"] then 
				      v1["taskState"] = v["taskState"];   -- 
					  v1["consumeTime"] =v["consumeTime"];  --任务剩余时长
					  v1["timeRatio"] =v["timeRatio"];  --任务时长
				   end 
			   end
		   end
	end
	
	
	upateXiangQing(); --更新
	
end






function onClick(_sender)
	local name = _sender:getName();
	_G.print("onClick");
	if name == "Button_back"  then
	    onCloseUi();
	elseif name=="Button_Rule" then --规则详情
	    _G.print("Button_Rule");
		taskJieShao();
	elseif name=="refreshBtn" then -- 刷新任务
	    _G.print("Button_refresh");
		 refreshTask();
    elseif name=="one_refreshBtn" then -- 一键刷新
	    _G.print("one_refreshBtn");
		oneKeyfreshTask();
	elseif name=="attBtn" then --属性按钮
	    _G.print("attBtn");
	    if(mAttXianqingShow == false) then
		   mAttXianqingShow = true;
		   attXianqingLayout:setVisible(true);
		   if curPosIndex == 0 then  --默认选择第一个
		      curPosIndex =1;
		   end
		   refreshSelectedCurBtn(); --点击当前属性按钮就会变小
		   refreshAttAddView();
		else
		   mAttXianqingShow = false;
		   attXianqingLayout:setVisible(false);
		end
	elseif name =="Panel_bottom" or name=="bottom" then --关闭任务详情
	       --curIndex = 0;
	       --hideTaskLayout();
    elseif name =="btn_jb_xianqing" then --点击羁绊头像弹出羁绊详情
	       --查看角色信息
		 local heroProp = _G.HeroTable():getItemById(taskInfoList[curIndex].heroId);--getProperty();
	     if heroProp ~= nil then
		    --local parterStrTemb =  _G.SuperTools():splitString(heroProp.parterStr, ";", 0)
		    -- _G.print("parterStrTemb="..parterStrTemb);
		    --local parterStr1;
		    --if parterStrTemb ~= nil then
		        --1|10021|900131
		       -- parterStr1 =  _G.SuperTools():splitString(parterStrTemb, "|", 1)
		   -- end 
            --if parterStr1 ~=nil then
			   _G.UIManager():FireEvent1s2f(_G.UE_SHOW, "templateHero", taskInfoList[curIndex].heroId, heroProp.defaultStar,"yingxiong_xiangqing2");
			--end
			
	   end 
		
	       
	elseif _G.SuperTools():hasTag(name, "taskPanel") == true or _G.SuperTools():hasTag(name, "Panel_icon")== true then --赋值任务列表
	        local index = _G.SuperTools():getNumByWidgetName(name, "_");
	        _G.print("=============index:"..index);
		    _G.sendC2SCmd("universeTask:getTime:"..uuid) -- 下发了任务状态  任务upid  和剩余时长
	        --nameUpId = taskInfoList[index].nameUpId;
		    
			curIndex = index;
			resetOriginPos();--复位任务位置
			if lastIndex == curIndex then --再次点击了任务，关闭任务详情，第三次点击呢：弹出
			   hideTaskLayout();
			else 
			    lastIndex = curIndex;
			    showTaskLayout();
				offsetPos(tasklist[index].taskPanel);
            end
			
			
			upateXiangQing();
			if _G.tonumber(taskInfoList[curIndex].taskState) ==1 or _G.tonumber(taskInfoList[curIndex].taskState) ==2 then  --任务完成或失败 领取奖励
			   local message = "universeTask:finishTask:"..taskInfoList[curIndex].nameUpId..":"..uuid; --领取奖励
		       _G.sendC2SCmd(message)	
			end
	elseif name =="btn_closeAtt" then  --关闭详情界面
	    if(mAttXianqingShow == false) then
		   mAttXianqingShow = true;
		   attXianqingLayout:setVisible(true);
		else
		   mAttXianqingShow = false;
		   attXianqingLayout:setVisible(false);
		end
	elseif name =="btn_closeTask" then  --关闭任务框
	       resetOriginPos();--复位任务位置
		   hideTaskLayout(); 
		   refleshBtnState(); --刷新任务状态
	end
	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end


function CustomTableViewCell_onTouch(_touchWidget, _row, _itemLayout)
	
	local col = _touchWidget:getUserString("MyIndex"); --名字就是列
	_G.print("row: " .. _row);
	_G.print("col: " .. col);
end

function onTouch(_sender, _type)
	local name = _sender:getName();
	--_G.print("=============name:"..name); 
	--_G.print("=============_type:".._type); 
	if _type==2 then 
	 if _G.SuperTools():hasTag(name, "selectRoleBtn") == true then  --选择上阵英雄的按钮
	  local index = _G.SuperTools():getNumByWidgetName(name, "_") - 1;
	   _G.print("=============index:"..index);
	   if taskInfoList[curIndex].taskState == -1 then  ---1未执行才可以上阵
	      local nameUpId = taskInfoList[curIndex].nameUpId;
		  local nHeroId =  taskInfoList[curIndex].heroId;
	      _G.UIManager():getUIViewByName("huodong_shikongxunluodui"):setUserString("SrcUIName", this:getName());
	      _G.UIManager():FireEvent4s(_G.UE_SHOW, "newMember", ""..index,""..nameUpId,nHeroId, "tanchu_shangzhenxuanze_skxld");
	   end

	 end
	 
	 
	 if _G.SuperTools():hasTag(name, "addHero_Panel") == true then   --点击已经上阵的头像，英雄下阵
	    _G.print("-------------------addHero_Panel111");
	    local index = _G.SuperTools():getNumByWidgetName(name, "_");
		_G.print("-------------------addHero_Panel111  index="..index);
		--正在执行任务的不能下阵
		
		if taskInfoList[curIndex].taskState == -1 then  ---1 未执行才可以下阵
		   if  Panel_BtnAddHero[index].selectRoleBtn:isVisible() == false then --当前位置有上阵英雄，下阵
		    _G.print("-------------------addHero_Panel222222222222222");
			--_G.print("taskInfoList[curIndex].nameUpId==="..taskInfoList[curIndex].nameUpId);
			--_G.print("taskInfoList[curIndex].heros[index]==="..taskInfoList[curIndex].heros[index]);
		    --local msg = "universeTask:outIntoHero:"..taskInfoList[curIndex].nameUpId..":"..taskInfoList[curIndex].heros[index];  --下阵当前英雄
		   --_G.sendC2SCmd(msg);
           local nHeroId =  taskInfoList[curIndex].heroId;
		   local nameUpId = taskInfoList[curIndex].nameUpId;
		   _G.UIManager():FireEvent4s(_G.UE_SHOW, "replaceMember", ""..index,""..nameUpId,nHeroId , "tanchu_shangzhenxuanze_skxld");
		  end 
		end
		
		

	    
	 end
	 
	 if _G.SuperTools():hasTag(name, "TaskList_State_Panel") == true then  --点击完成任务图标或失败图标，领取奖励或刷新任务
	    local index = _G.SuperTools():getNumByWidgetName(name, "_");
		_G.print("TaskList_State_Panel index="..index);
		curIndex = index;
	    local nameUpId = taskInfoList[index].nameUpId;
		--offsetPos(tasklist[index].taskPanel);
		resetOriginPos();--复位任务位置
		if lastIndex == curIndex then --再次点击了任务，关闭任务详情，第三次点击呢：弹出
			   hideTaskLayout();
			else 
			    lastIndex = curIndex;
			    showTaskLayout();
				offsetPos(tasklist[index].taskPanel);
        end
		
		upateXiangQing();
		local message = "universeTask:finishTask:"..taskInfoList[index].nameUpId..":"..uuid; --领取奖励
		_G.sendC2SCmd(message)	
	 end
	 
	 if _G.SuperTools():hasTag(name, "awards") == true then  --点击奖励，弹出奖励物品介绍
	    local index = _G.SuperTools():getNumByWidgetName(name, "_");
		_G.print("awards index="..index);
		local itemId = taskAwardList[index][4]:getUserString("id");
		_G.UIManager():FireEvent1s(_G.UE_SHOW, itemId, "tanchu_tips");
		
	 end
	 
	 
	  --if _G.SuperTools():hasTag(name, "task_item") == true then  --任务栏头像，弹出羁绊英雄介绍
	    --local index = _G.SuperTools():getNumByWidgetName(name, "_");
		--_G.print("task_item index="..index);
		--curIndex = index;
	    --local nameUpId = taskInfoList[index].nameUpId;
		
		--resetOriginPos();--复位任务位置
		--if lastIndex == curIndex then --再次点击了任务，关闭任务详情，第三次点击呢：弹出
			   --hideTaskLayout();
			--else 
			    --lastIndex = curIndex;
			    --showTaskLayout();
				--offsetPos(tasklist[index].taskPanel);
        --end
		
		--upateXiangQing();
		--查看角色信息
		 --local heroProp = _G.HeroTable():getItemById(taskInfoList[index].heroId);--getProperty();
	     --if heroProp ~= nil then
	        --_G.UIManager():FireEvent1s2f(_G.UE_SHOW, "templateHero", taskInfoList[index].heroId, heroProp.defaultStar,"yingxiong_xiangqing2");
	     --end 
		
	-- end
	 
	 if _G.SuperTools():hasTag(name, "positionBtn") == true then  --查看当前位置 属性加成
	    
	    local index = _G.SuperTools():getNumByWidgetName(name, "_");
		_G.print("onTouch===="..index);
		curPosIndex = index; 
		refreshSelectedCurBtn(); --点击当前属性按钮就会变小
		refreshAttAddView();
	  end
	 
	 if _G.SuperTools():hasTag(name, "btn_zhixing") == true then  --执行任务
	    
	    _G.print("——-------btn_zhixing");
		local nameUpId = taskInfoList[curIndex].nameUpId;
		_G.sendC2SCmd("universeTask:fightTask:"..nameUpId..":"..uuid) -- 下发了任务状态  任务upid  和剩余时长
	 end
	  
	if _G.SuperTools():hasTag(name, "btn_lizhijixing") == true then  --执行任务
        _G.print("——-------btn_lizhijixing");
		local nameUpId = taskInfoList[curIndex].nameUpId;
		local rmbFinishCount = taskInfoList[curIndex].rmbFinish; --立即完成任务消耗的钻石数
		if rmbFinishCount ~= nil then
		   _G.UIManager():FireEvent4s(_G.UE_SHOW, _G.TextManager():getText2("st_secret_tips5",rmbFinishCount), "", "skxld:lijiwancheng",_G.tostring(nameUpId), "tanchukuang_skxld");
		 end
	end
	
	if _G.SuperTools():hasTag(name, "btn_lingqujianli") == true then  --领取奖励
        _G.print("——-------btn_lingqujianli");
		local message = "universeTask:finishTask:"..taskInfoList[curIndex].nameUpId..":"..uuid; --领取奖励
		_G.sendC2SCmd(message)	
	end

  end
	
	
end

function offsetPos(_layout)
     
     --resetItemPosition();
	--LastitemLayout = _layout;
	_layout:setPositionXY(_layout:getPosition().x-offset,_layout:getPosition().y)
end

function resetItemPosition() --重新设置ItemLayout的位置
     
	  --回归任务列表的位置
	  resetOriginPos();
      --if LastitemLayout~= nil then
	    -- LastitemLayout:setPositionXY(LastitemLayout:getPosition().x+offset,LastitemLayout:getPosition().y)
	  --end
end

function resetOriginPos()
      for i=1,#tasklist do
	       tasklist[i].taskPanel:setPositionXY(originPos[i].x,originPos[i].y);
	  end
end 
function showTaskLayout()  -- 展示任务详情 show状态？先播disappear动画在播appear动画:appear动画
         if(mBianqiangShow == false) then
		    _G.print("start appear");
			mBianqiangShow = true;
			taskXianqingLayout:setVisible(true);
			mAction:play("appear", false);
			
		else	
		    _G.print("start Disappear");
			--mBianqiangShow = false;
			mAction:setAnimationEndCallFunc("disappear", this:getName(), "1"); 
			mAction:play("disappear", false);
			taskXianqingLayout:setVisible(false);
			
		end

end

function hideTaskLayout()  -- 隐藏任务详情 show状态？先播disappear动画  //再次点击当前任务 隐藏
		if mBianqiangShow == true then
		  _G.print("start Disappear");
		  mBianqiangShow = false;
		  --mAction:setAnimationEndCallFunc("disappear", this:getName(), "1"); 
		  mAction:play("disappear", false);
		  taskXianqingLayout:setVisible(false);
		else 
		   	_G.print("start show");
			mBianqiangShow = true;
			taskXianqingLayout:setVisible(true);
			mAction:play("appear", false);
			offsetPos(tasklist[curIndex].taskPanel);
		end

end
--action回调接口
function ActionTimeLine_onFinished(_animationName, _key)
	_G.print("==============_animationName:".._animationName.."   _key:".._key);
	if _key == "1" then
		if(_animationName == "disappear") then
				mBianqiangShow = false;
				showTaskLayout();
		end
	end
end

--function testremove()
--      local test =  { 'a','b','c','d','e','f','g','h','i','j','k','l','m','n','o','p'}
--      local test2 =  {"hello", {'a1','b1','c1' }, {'c2','b2','c2'}};
--     removeTable(test);
--      removeTable(test2);
	  
--end


 function onCloseUi()
		_G.UIManager():FireEvent(_G.UE_SHOW, "main");
		_G.sendC2SCmd("universeTask:addHeroOut"); -- 下阵所有未执行任务的英雄
		this:close();
 end
 
function removeTable(_nTable)
    for i = #_nTable,1, -1 do
       _G.table.remove(_nTable,i)
    end
	dump(_nTable)
end

function dump(_table)
    for k,v in _G.pairs( _table ) do
        _G.print(k)
        _G.print(v)
        _G.print("*********")
    end
end


--根据当前任务来刷新任务详情
function upateXiangQing()
         --_G.print("#taskInfoList[curIndex].heros=="..#taskInfoList[curIndex].heros);
		if #taskInfoList[curIndex].heros > 0 then  
		   -- _G.print("+++++++++tips_shangzheng_layouts false");
		    tips_shangzheng_layouts:setVisible(false);
		else --没上阵英雄
		   _G.print("+++++++++tips_shangzheng_layouts true");
		   tips_shangzheng_layouts:setVisible(true);
		end
		
		for i=1,3 do
		   Panel_BtnAddHero[i].selectRoleBtn:setVisible(true);
		end
		 for i=1, #taskInfoList[curIndex].heros do
		   --if Panel_Spine[i]:isVisible() == true then --清理上一个spineid
		      --_G.SuperTools():removeAllSpine(roleIcon[i]);
		      --Panel_Spine[i]:setVisible(false);  
			  Panel_BtnAddHero[i].selectRoleBtn:setVisible(false);
			--end
		 end 
		 
		 for k,v in _G.pairs(taskInfoList[curIndex].heros) do   --更新当前任务派遣英雄spine
	     --for j=1,#taskInfoList[curIndex].heros do --更新当前任务派遣英雄spine
		    
		    --Panel_Spine[k]:setVisible(true);
		    local curHeroId =taskInfoList[curIndex].heros[k];
			_G.print("curHeroId="..curHeroId);
		    local curHeroProp = _G.HeroManager():getHeroFromCallMap(curHeroId):getProperty();
		    local curHeroBasicProp = curHeroProp:getHeroData();
		    --_G.SuperTools():removeAllSpine(roleIcon[j]);
		    --_G.SuperTools():displaySpine(roleIcon[k], curHeroBasicProp.cardSpineId,"action0",0.3);
			_G.print("curHeroBasicProp.photoId="..curHeroBasicProp.photoId);
			
			Panel_BtnAddHero[k].materialPhoto:loadTexture(""..curHeroBasicProp.photoId);--派遣英雄按钮的头像
		    Panel_BtnAddHero[k].materialBackground:loadTexture("".._G.itemBackgroundMap[curHeroProp:getStar()]); 
	        Panel_BtnAddHero[k].materialKuang:loadTexture("".._G.itemKuangMap[curHeroProp:getStar()]);
			Panel_BtnAddHero[k].selectRoleBtn:setVisible(false);

        end
		
		--更新左侧的任务信息
		
		 _G.SuperTools():removeAllCountDown(this:getName())
	
	for i=1,4 do
		   _G.print("#taskInfoList=="..#taskInfoList);
		   --local str1 = taskInfoList[i].nameUp;
	       --local str2 = taskInfoList[i].nameDown;
		   
		   --_G.print("str2=="..str2);
		   tasklist[i].task_list_des1:setString(taskInfoList[i].nameUp);
		    _G.print("nameUp==");
		   tasklist[i].task_list_des2:setString(taskInfoList[i].nameDown);
		   --_G.print("nameDown==");
           --更新任务的进度条
		   -- taskInfoList[_index].taskState  --任务状态  -1未执行  0正在执行（任务中） 1任务完成 2任务失败
	    --if taskInfoList[i].taskState ==0 then
	       --local _totalTime = _G.math.ceil(_G.tonumber(taskInfoList[i].taskTime)/ 1000);
	       --local _leftTime  = _G.math.ceil(_G.tonumber(taskInfoList[i].consumeTime)/ 1000);
           --_G.SuperTools():createCountDown(_leftTime, "skxld_loadBar_"..i, _G.UE_UPDATE_DATA, this:getName(), tasklist[i].LoadingBar_Text,tasklist[i].LoadingBar,_totalTime,true);
		--elseif taskInfoList[i].taskState ==-1 then
		    --tasklist[i].LoadingBar:setPercent(0); 
		--else 
		    --tasklist[i].LoadingBar:setPercent(0); 
		--end
    end 
	   
       selectTask(curIndex);
	   updateFriends(); --刷新羁绊英雄
	   updateTaskborderBg(); -- 根据任务星级显示任务底框
       refreshTaskAwards();--刷新当前任务显示
	   refreshExtraAttribute(); --更新额外属性显示
	   refreshExecuteTaskBtn(); --刷新执行任务的按钮
	   updateZuanshi(); -- 更新钻石
	   updateCurTaskStar(); -- 更新当前任务的星级
       updateCurTaskDes(); -- 更新当前任务的描述
	   refleshTaskCount();
	   refleshCountZuanShi();
	   gengxingZhuangshi(); 
end
 
--设置当前选择按钮
function onClickCurBtn(_index)
	for i = 1, #Panel_BtnAddHero do
		if i ~= _index then
			Panel_BtnAddHero[i].memberSelectBoxList[i]:setVisible(false);
		else
			Panel_BtnAddHero[i].memberSelectBoxList[i]:setVisible(true);
		end
	end
	
end

function selectTask(_index)
   _G.print("selectTask:curIndex=="..curIndex);
   --选择对应的任务
   tujian_zhanli_text:setString(taskInfoList[_index].taskPower); --推荐战力
    local bluecolor = "#2bcc2b";--绿色
    local redcolor = "#ff0000";--红色
	local task_cgl2 = _G.RichText:create(task_cgl);
   if _G.tonumber(taskInfoList[_index].taskSuccess) > 0 then --显示绿色
      task_cgl2:setString(bluecolor..taskInfoList[_index].taskSuccess.."%") --成功率
   else --小于0显示红色
       task_cgl2:setString(redcolor..taskInfoList[_index].taskSuccess.."%") --成功率
   end

   updateTaskTime(_index); --刷新任务呢时间
    
end

--倒计时
        --local startTime = _G.tonumber(content["startTime"])
	    --local endTime = _G.tonumber(content["endTime"])
	    --local nowTime = _G.tonumber(content["nowTime"])
	    --setHuodongTime(startTime, nowTime, endTime)
		
		
function updateTaskTime(_index) --刷新任务呢时间
      _G.print("updateTaskTime:".._G.math.ceil(_G.tonumber(taskInfoList[_index].consumeTime)/ 1000));
     setLeftTime(_G.math.ceil(_G.tonumber(taskInfoList[_index].consumeTime)/ 1000))	 
end

function setLeftTime(_left)
     
	 --_G.SuperTools():removeCountDown("skxld_leftTime",this:getName())
	-- taskInfoList[_index].taskState  --任务状态  -1未执行  0正在执行（任务中） 1任务完成 2任务失败
	if (_left > 0 and taskInfoList[curIndex].taskState ==0) then
	     local _totalTime = _G.math.ceil(_G.tonumber(taskInfoList[curIndex].taskTime)/ 1000);
	     local _leftTime  = _G.math.ceil(_G.tonumber(taskInfoList[curIndex].consumeTime)/ 1000);
		--_G.SuperTools():createCountDown(_left, "skxld_leftTime", _G.UE_UPDATE_DATA, this:getName(), task_time)
		_G.SuperTools():createCountDown(_leftTime, "skxld_loadBar_"..curIndex, _G.UE_UPDATE_DATA, this:getName(), task_time,main_LoadingBar,_totalTime,true);
	elseif 	taskInfoList[curIndex].taskState == -1 then  -- -1未执行
	    local ntime =  formatSeconds(_G.math.ceil(_G.tonumber(taskInfoList[curIndex].consumeTime)/1000));
	    task_time:setString(ntime);
		main_LoadingBar:setPercent(100);
	else   --1任务完成 2任务失败
	   task_time:setString("00:00:00")
	   main_LoadingBar:setPercent(0);
	end

end


function formatSeconds(value)  --秒 切换为 时分秒
        local secondTime = value;  --// 秒
        local minuteTime = 0; --// 分
        local hourTime = 0;  --// 小时
        if secondTime > 60  or secondTime == 60 then  --//如果秒数大于60，将秒数转换成整数
            --//获取分钟，除以60取整数，得到整数分钟
            minuteTime = _G.math.floor(secondTime / 60);
           -- //获取秒数，秒数取佘，得到整数秒数
            secondTime = _G.math.floor(secondTime % 60);
            --//如果分钟大于60，将分钟转换成小时
            if minuteTime >  60 or minuteTime == 60 then
                --//获取小时，获取分钟除以60，得到整数小时
                hourTime = _G.math.floor(minuteTime / 60);
                --//获取小时后取佘的分，获取分钟除以60取佘的分
                minuteTime = _G.math.floor(minuteTime % 60);
            end
        end
        local result = _G.math.floor(secondTime);  --"秒"
		 if result < 10 then
		    result = "0"..result;
		 end
        
		if minuteTime < 10 then
			   minuteTime = "0"..minuteTime;  
		end
		
		if hourTime < 0 then
		   hourTime = "0"..hourTime;
		end
         result =hourTime..":".. minuteTime ..":" ..result; 
		_G.print("result="..result);
        return result;
end
  
--根据模板id来显示羁绊
function updateFriends()
    --刷新任务羁绊的头像
	for i=1,4 do
	   _G.print("taskInfoList[i].heroId="..taskInfoList[i].heroId);
	   local heroProp = _G.HeroTable():getItemById(taskInfoList[i].heroId);--getProperty();
	   if heroProp ~= nil then
		    --local parterStrTemb =  _G.SuperTools():splitString(heroProp.parterStr, ";", 0)
		     --_G.print("parterStrTemb="..parterStrTemb);
		    --local parterStr1;
		    --if parterStrTemb ~= nil then
		        --1|10021|900131
		       -- parterStr1 =  _G.SuperTools():splitString(parterStrTemb, "|", 1)
		    --end 
		 
		    --_G.print("parterStr1="..parterStr1);
		    --if  parterStr1~=nil then  --根据模板ID获得到羁绊ID
		      --local heroProp = _G.HeroTable():getItemById(parterStr1);
			  tasklist[i].task_list_icon:loadTexture(heroProp.headIcon); --任务头像icon
			  if i==curIndex then --当前选择的任务
			     --task_jb_icon_bg
		         task_jb_icon:loadTexture(heroProp.headIcon);  --任务详情头像icon
		      end 
		    --end 
	        
	   end 
	end
end

function updateTaskborderBg() --更新任务新建刷新底框颜色
    --更新任务新建刷新底框颜色
  for i=1,4 do
      if     taskInfoList[i].taskLv ==1 then --灰色
	         tasklist[i].task_list_bg:loadTexture("40030");
      elseif taskInfoList[i].taskLv ==2	then --绿色
	         tasklist[i].task_list_bg:loadTexture("40028");
      elseif taskInfoList[i].taskLv ==3	then --蓝色
	         tasklist[i].task_list_bg:loadTexture("40026");
      elseif taskInfoList[i].taskLv ==4	then --紫色
	         tasklist[i].task_list_bg:loadTexture("40024");
      elseif taskInfoList[i].taskLv ==5	then --橙色
	         tasklist[i].task_list_bg:loadTexture("40018");
      elseif taskInfoList[i].taskLv ==6	then --红色
	         tasklist[i].task_list_bg:loadTexture("40020");
      elseif taskInfoList[i].taskLv ==7	then --金色
	         tasklist[i].task_list_bg:loadTexture("40022");
	  end
	  --更新任务进行状态显示  -1未执行  0正在执行（任务中） 1任务完成 2任务失败
	  if taskInfoList[i].taskState == 1 then --成功
	     tasklist[i].taskList_State_Panel:setVisible(true);
		 tasklist[i].task_list_result:loadTexture("30062");
	  elseif taskInfoList[i].taskState == 2 then --失败
	     tasklist[i].taskList_State_Panel:setVisible(true);
		 tasklist[i].task_list_result:loadTexture("30061");
	  else -- -1未执行  0正在执行（任务中）
	     tasklist[i].taskList_State_Panel:setVisible(false);
	  end
	 
  end
end


function  refreshTask() --刷新未执行的任务
      local zuanshi = _G.tonumber(_G.UserManager():getRmb());
	  local currVip = _G.UserManager():getVipLv();
	  if taskCount < 1 then  --剩余任务次数用完了
	     --if currVip < 16 then  --VIP提示玩家没有任务次数，可以通过升级vip升级次数，是否继续花xxx钻石刷新
		   -- _G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("st_secret_xianzhi"), "", "vip_No_refresh", "tanchukuang_skxld");
		--else   --若玩家vip=16就提示玩家没有任务次数，是否继续花xxx钻石刷新
		     _G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("st_secret_VIP",rmbRefreshRmb), "", "skxld:refresh", "tanchukuang_skxld");
		--end
	     
	  else
	    if zuanshi < _G.tonumber(rmbRefreshRmb) then --钻石不够
		--通知跳转商城  Todo
		   _G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("notEnoughRmb"), "", "pay:openUi", "tanchukuang_skxld");	
	       else  --刷新任务 弹出提示
		   _G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("st_secret_tips1",rmbRefreshRmb), "", "skxld:refresh", "tanchukuang_skxld");
		end
	    
	  end
	 
end

function refreshTaskAwards() --刷新各任务的奖励
      _G.print("#taskInfoList[curIndex].awards"..#taskInfoList[curIndex].awards.."");
      --多少个奖励

	  local countAwards = #taskInfoList[curIndex].awards;   
	  for i=1,3 do -- 显示
	      if i < countAwards or i == countAwards  then
	        taskAwardList[i][4]:setVisible(true);
		  else
		    taskAwardList[i][4]:setVisible(false);
		  end
	  end
	   


		for k,v in _G.pairs(taskInfoList[curIndex].awards) do -- 显示奖励物品icon
			local t = v["t"]
			if t == 4 then --道具
				local id = v["id"]
				local nums = v["v"]
				local itemBase = _G.ItemTable():getItemById(id);--获取物品基础属性;
				local photoId = itemBase.photoId;
				local startlv = itemBase.startLv;			
				local mitembgId = _G.getPinjieBackground(startlv);				
				local mitemkuangId = _G.getPinjieColor(startlv);
				taskAwardList[k][0]:loadTexture(mitembgId)
				taskAwardList[k][2]:loadTexture(mitemkuangId)
				--local frameIcon = getItemFrame(itemBase)
				taskAwardList[k][1]:loadTexture(photoId)
				taskAwardList[k][3]:setText("x"..nums)
		--		needItem:setUserString("itemId",""..itemId[i+1]);
				taskAwardList[k][4]:setUserString("id",id)
			elseif 	t == 0 then --金币
				local nums = v["v"];
				if nums > 10000 then
	    		local tmp = _G.math.ceil(nums/10000).._G.TextManager():getText("ten_thousand")
		    		nums = tmp 
		    	end	
				taskAwardList[k][1]:loadTexture("5044")
				taskAwardList[k][3]:setText("x"..nums)
				taskAwardList[k][4]:setUserString("id","8717")
			elseif 	t == 1 then --钻石
				local itemId = 8719
				local nums = v["v"];
				local itemBase = _G.ItemTable():getItemById(itemId);
				local startLv = itemBase.startLv;
				local kuangIcon = _G.getPinjieColor(startLv);
				local bgIcon = _G.getPinjieBackground(startLv);
				taskAwardList[k][0]:loadTexture(bgIcon)
				taskAwardList[k][2]:loadTexture(kuangIcon)
				taskAwardList[k][1]:loadTexture("5030")
				taskAwardList[k][3]:setText("x"..nums)
		--		needItem:setUserString("itemId", ""..1);	
				taskAwardList[k][4]:setUserString("id",itemId)
			elseif t == 8 then --徽章
				--jianli_item_icon:loadTexture("5203")
				local nums = v["v"];
				local itemId = 8721
				local itemBase = _G.ItemTable():getItemById(itemId);
				local startLv = itemBase.startLv;
				local kuangIcon = _G.getPinjieColor(startLv);
				local bgIcon = _G.getPinjieBackground(startLv);
				taskAwardList[k][0]:loadTexture(bgIcon)
				taskAwardList[k][2]:loadTexture(kuangIcon)
				taskAwardList[k][1]:loadTexture("5203")
				taskAwardList[k][3]:setText("x"..nums)
		--		needItem:setUserString("itemId", ""..1);	
				taskAwardList[k][4]:setUserString("id",itemId)
			end	
		end	
end


function refreshExtraAttribute() --更新额外属性奖励  
    if taskInfoList[curIndex].isHaveAtt ==1 then -- 1有 0无
	   etrAttAwards[4]:setVisible(true);
	   etrAttAwards[2]:loadTexture(getAttData(taskInfoList[curIndex].taskAttType,2)); 
       _G.print("taskInfoList[curIndex].taskAttType==="..taskInfoList[curIndex].taskAttType);	
       _G.print("taskInfoList[curIndex].attType=="..taskInfoList[curIndex].attType);	   
	   local attStrCount= getAttData(taskInfoList[curIndex].taskAttType,1).."+";  -- 攻击+
	   if _G.tonumber(taskInfoList[curIndex].attType)==0 then  --0：随机属性 （0：随机属性  1：固定属性）
	       attStrCount =attStrCount..taskInfoList[curIndex].taskAttMinValue.."~"..taskInfoList[curIndex].taskAttMaxValue;
	   else
	       attStrCount =attStrCount..taskInfoList[curIndex].taskAttValue;  --固定属性值
	   end
	   
	   _G.print("------------taskInfoList[curIndex].attSuccess ======="..taskInfoList[curIndex].attSuccess);
	   local str  = "#FFFF00".. _G.TextManager():getText("st_secret_tips3").."#15EA0F"..taskInfoList[curIndex].attSuccess.."%".."#FFFF00".._G.TextManager():getText("st_secret_tips4");
	   etrAttAwards[3]:setString(attStrCount);
	   etrAttAwards[5]:setString(str); 
	else --无就隐藏
	    etrAttAwards[4]:setVisible(false);
    end	
end

function taskJieShao() --任务介绍
    _G.UIManager():FireEvent1s(_G.UE_SHOW,"skxld","tanchu_zuiqiangwangzhe_guizeshuoming"); --提示需要改
end

function getAttData(_ar0,_arg1)  --参数1:什么类型的属性 参数2: 1:代表获取属性名称 2:代表获取属性图标
  local attTextureId;
  local attName;
  if _ar0 == 1 then --攻击 
    attTextureId = "5084"; 
	attName = _G.TextManager():getText("gongji");
  elseif  _ar0 == 2 then  --命中
    attTextureId = "5377"; 
	attName =  _G.TextManager():getText("mingzhong");
  elseif  _ar0 == 3 then  --暴击
    attTextureId = "5371"; 
	attName = _G.TextManager():getText("baoji");
  elseif  _ar0 == 4 then  --生命
    attTextureId = "5083"; 
	attName = _G.TextManager():getText("shengming");
  elseif  _ar0 == 5 then  --闪避
    attTextureId = "5372"; 
	attName = _G.TextManager():getText("shanbi");
  elseif  _ar0 == 6 then  --韧性
    attTextureId = "5370"; 
	attName = _G.TextManager():getText("renxing");
  elseif  _ar0 == 7 then  --物穿
    attTextureId = "5369"; 
	attName = _G.TextManager():getText("wulichuantou");
  elseif  _ar0 == 8 then   --护甲
    attTextureId = "5082"; 
	attName = _G.TextManager():getText("wulihujia");
  elseif  _ar0 == 9 then  --法抗
    attTextureId = "5366"; 
	attName = _G.TextManager():getText("mofakangxing");
  elseif  _ar0 == 10 then --法穿
    attTextureId = "5374"; 
	attName = _G.TextManager():getText("mofachuantou");
    
  end
   local returnStr;
   if _arg1 ==1 then --1:代表获取属性名称
      returnStr  = attName;
   else 
     returnStr  = attTextureId; --2:代表获取属性图标
   end
  return returnStr;
end

---属性页面
function refreshAttAddView() --刷新属性加成页面
        _G.print("++++++++curPosIndex==="..curPosIndex);
        for k,v in _G.pairs(onLoadPositionAttList[curPosIndex][1]) do --遍历数组
		    _G.print("++++++++k==="..k);
			--_G.print("++++++++attType==="..attType);
			--_G.print("++++++++attValue==="..attValue);
			--_G.print("++++++++v[attType]="..v["attType"]);
			--_G.print("++++++++v[attValue]="..v["attValue"]);
			--if _G.tonumber(onLoadPositionAttList[curPosIndex][2]) <= 6  then  
                positionAttList[7][2]:setVisible(false);  	
                positionAttList[8][2]:setVisible(false);  
                positionAttList[9][2]:setVisible(false);
           -- else 
               -- positionAttList[7][2]:setVisible(true);  	
               -- positionAttList[8][2]:setVisible(true);  
                --positionAttList[9][2]:setVisible(true);			
			--end
		--1.攻击 <-(原来属性序号1)
		--2.生命 <-(原来属性序号4)
		--3.物穿 <-(原来属性序号7)
		--4.护甲 <-(原来属性序号8)
		--5.法穿 <-(原来属性序号10)
		--6.法抗  <-(原来属性序号9)
		   
		local tembIndex;
		local mAttType = _G.tonumber( v["attType"]);
		_G.print("+++++++++++====mAttType="..mAttType);
		if mAttType == 1 or mAttType == 4 or mAttType == 7 or mAttType == 8 or mAttType == 9 or mAttType == 10  then
			if mAttType==1 then
			   tembIndex = 1;
			elseif mAttType==4 then
			   tembIndex = 2;
			elseif mAttType==7 then
			   tembIndex = 3;
			elseif mAttType==8 then
			   tembIndex = 4;
			elseif mAttType==10 then
			   tembIndex = 5;
			elseif mAttType==9 then
			   tembIndex = 6;
			end
			
			 local bluecolor = "#2bcc2b";--绿色
			 local whilecolor = "#FFFFFF";--白色
			 local newPropValue = _G.RichText:create(positionAttList[tembIndex][1]); --位置变了
			if _G.tonumber(v["attValue"]) > 0 then  --大于0显示绿色
		       newPropValue:setString(bluecolor.."+"..v["attValue"]);   --复制位置
			else
			   newPropValue:setString(whilecolor.."+"..v["attValue"]);   --复制位置
			end
		end
	end

end

function refreshSelectedCurBtn() --选择当前按钮
       --复位全部位置
	   for i=1,5 do
	      --attBtnList[i]:setScale(1.0);
		  attBtnBg[i]:loadTextureNormal("10223")
		  attBtnBg[i]:loadTexturePressed("10223")
		  --attBtnBg[i]:restoreLastContentSize();
	   end
	    _G.print("refreshSelectedCurBtn");
	   	attBtnBg[curPosIndex]:loadTextureNormal("40043")
		attBtnBg[curPosIndex]:loadTexturePressed("40043")
		--attBtnBg[curPosIndex]:restoreLastContentSize();
  
end

--刷新执行任务按钮显示文字
function refreshExecuteTaskBtn()
    goBtnList[2]:setVisible(false);  --执行
    goBtnList[2]:setTouchEnabled(false);	
	goBtnList[3]:setVisible(false);
	goBtnList[3]:setTouchEnabled(false);
	goBtnList[4]:setVisible(false);  --执行
    goBtnList[4]:setTouchEnabled(false);
	goBtnList[5]:setVisible(false);  --执行
		-- taskInfoList[_index].taskState  --任务状态  -1未执行  0正在执行（任务中） 1任务完成 2任务失败
	if     taskInfoList[curIndex].taskState == -1 then --执行
	       _G.SuperTools():batchSetColor(goBtnList[2],_G.Color3B.WHITE);
	       goBtnList[2]:setVisible(true);
		   goBtnList[2]:setTouchEnabled(true);
	elseif taskInfoList[curIndex].taskState == 0 then --立即完成
	       goBtnList[3]:setVisible(true); 
		   goBtnList[3]:setTouchEnabled(true);
    elseif taskInfoList[curIndex].taskState == 1 then --1任务完成
	       goBtnList[4]:setVisible(true);  --执行
           goBtnList[4]:setTouchEnabled(true);
	elseif taskInfoList[curIndex].taskState == 2 then --任务失败
	       goBtnList[5]:setVisible(true);  --执行
	end
	--没上阵英雄 执行按钮设置禁用
	if #taskInfoList[curIndex].heros < 1 then  
		  goBtnList[2]:setTouchEnabled(false);
		  _G.SuperTools():batchSetColor(goBtnList[2], _G.MyColor3B.GRAY);
	end
	
end

function updateZuanshi() -- 更新钻石
     local diamondNum = _G.UserManager():getRmb();
	 zhujiemian_diamondText:setString(diamondNum);
end

function updateCurTaskStar() --当前任务的星级
    for i=1, 7 do
	   starList[i]:setVisible(false);
	end
	
	for i =1, taskInfoList[curIndex].taskLv do
	    starList[i]:setVisible(true);
	end
end

function updateCurTaskDes() 
      taskCenter_des:setString(taskInfoList[curIndex].taskCenter);
end

function oneKeyfreshTask()
      local zuanshi = _G.tonumber(_G.UserManager():getRmb());
	  local currVip = _G.UserManager():getVipLv();
	  if taskCount < 1 then  --剩余任务次数用完了
	    --if currVip < 16 then  --VIP提示玩家没有任务次数，可以通过升级vip升级次数，是否继续花xxx钻石刷新
		    --_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("st_secret_xianzhi"), "", "vip_No_refresh", "tanchukuang_skxld");
		--else   --若玩家vip=16就提示玩家没有任务次数，是否继续花xxx钻石刷新
		     _G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("st_secret_VIP",oneKeyRefreshRmb), "", "skxld:oneKeyRefresh", "tanchukuang_skxld");
		--end
	  else
	     if zuanshi < _G.tonumber(oneKeyRefreshRmb) then --钻石不够
	     --通知跳转商城  Todo
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("notEnoughRmb"), "", "pay:openUi", "tanchukuang_skxld");	
	     else  --刷新任务 弹出提示
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("st_secret_yijianshuaxin2",oneKeyRefreshRmb), "", "skxld:oneKeyRefresh", "tanchukuang_skxld");
	     end  
	  end
	 
end

function refleshTaskCount()
     today_left_time_value:setString(""..taskCount.."/"..allCount);
end

function refleshCountZuanShi()
    --_G.print("+++++++++++++++++++++++_G.math.ceil(useRmb/mustOutRmb)===".._G.math.ceil(useRmb/mustOutRmb));
    _G.print("useRmb=="..useRmb);
	_G.print("mustOutRmb==="..mustOutRmb);
    wishingProcess:setPercent((useRmb/mustOutRmb)*100); 
    huafeiCount_txt:setString(""..useRmb.."/"..mustOutRmb);
end

function refleshAtTime()--到点了就刷新任务
     left_next_TimeReflsh =  _G.math.ceil(left_next_TimeReflsh/ 1000) 
    _G.MyTimer():unregisterAgent("refleshAtTime", this:getName());
	_G.MyTimer():registerAgent("refleshAtTime", "refleshAtTime_animation", this:getName(), 1, -1, false); 
end

function refleshAtTime_animation()
     --_G.print("++++++++++++++refleshAtTime_animation=="..left_next_TimeReflsh);
	 local nlefttime = _G.tonumber(left_next_TimeReflsh);
	 if nlefttime < 0 or nlefttime == 0  then --到时间了告诉服务器开始刷新任务吧
	    _G.MyTimer():unregisterAgent("refleshAtTime", this:getName());
		_G.sendC2SCmd("universeTask:openUi:"..uuid)	
	 end
	 left_next_TimeReflsh = left_next_TimeReflsh -1;
end

function gengxingZhuangshi()
    nd_rmb1_txt:setString(""..rmbRefreshRmb);
    nd_rmb2_txt:setString(""..oneKeyRefreshRmb);
end

function refleshBtnState()  --刷新失败任务
     if taskInfoList[curIndex].taskState == 2  then
        local message = "universeTask:finishTask:"..taskInfoList[curIndex].nameUpId..":"..uuid; --任务失败
        _G.sendC2SCmd(message)	
	 end
end