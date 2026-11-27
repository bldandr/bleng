unit TypesEditor;
    
interface

type 
    {Здесь указатели на все стурктуры}
    pList = ^tList;
    pLine = ^tLine;

    
    {Структура динамического списка символов}
    tList = record
                c: char;
                prev: pList;
                next: pList;
            end;
    
    {Структура динамического списка строк}
    tLine = record
                line: pList;
                prev: pLine;
                next: pLine;
            end;

var 
    List: pList; {Общий динамический список всех символов}
    Lines: pLine;

    
implementation

begin
    List := nil;
    lines := nil;
end.