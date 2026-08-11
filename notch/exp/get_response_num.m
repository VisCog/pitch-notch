function [result, endSecs] = get_response_num(answer,keyboardnum)
FlushEvents('keyDown');

KbName('UnifyKeyNames')

firstKey = KbName('1');
secondKey = KbName('2');

t1 = GetSecs;
keyState = 0;
while keyState == 0
	[keyIsDown, endSecs, keyCode] = KbCheck(keyboardnum);
    % [keyIsDown, endSecs, keyCode] = KbCheck();
    if answer == 1
        if keyCode(firstKey)
            result = 1;
            keyState = 1;
            break;
        elseif keyCode(secondKey)
            result = 0;
            keyState = 1;
            break;
        elseif keyCode(KbName('q'))
            Screen('CloseAll');
            ShowCursor;
            break;
        end
    elseif answer == 2
        if keyCode(firstKey)
            result = 0;
            keyState = 1;
            break;
        elseif keyCode(secondKey)
            result = 1;
            keyState = 1;
            break;
        elseif keyCode(KbName('q'))
            Screen('CloseAll');
            ShowCursor;
            break;
        end
    end
end
         

end

