

local calltime = 0;

function click()
	_G.print("click in lua");
	_G.print(this:GetName());
	function insideFun()
		_G.print("i am inside function");
	end
end
function printName(p)
   _G.print(p:GetName());
end
function printNumber(numb1,numb2,numb3,numb4)
 --	print(numb1);
 _G.print("1:"..numb1.." 2:"..numb2.." 1:"..numb3.." 4:"..numb4);
 _G.print("I can print more ,am I strong or not");
 click();
 _G.print(this:GetName());
 insideFun();
end

function funInfun(p)
	if(calltime > 20) then
		return;
	end
	calltime = calltime + 1;
	_G.print("i am a function called by C function which called by lua function");
	printName(p);
end


function onClick(_sender)
	print("click")
end	

function onRelease(_sender)
	print("onRelease")
	local p = _sender.__ICroppedRectangle__:getPosition();
	p.left = p.left - 2;
	p.top = p.top - 2;
	_sender:setPosition(p);
end	

function onPress(_sender)
	print("onPress")
	local p = _sender.__ICroppedRectangle__:getPosition();
	p.left = p.left + 2;
	p.top = p.top + 2;
	_sender:setPosition(p);
end	



