{$MODE TP}

program qq;

uses interpreter, editor;

begin
  {Если есть параметры - открываем файл из параметра, иначе открываем main.b}
  {if ParamCount = 0 then MainInterpreter('krolik.b')
  else MainInterpreter(ParamStr(1));}
end.