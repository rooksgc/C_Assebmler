#include <windows.h>
#include "Panel.h"

APanel::APanel(unsigned short x_pos, unsigned short y_pos, unsigned short width, unsigned short height, CHAR_INFO *screen_buffer, unsigned short screen_width)
    : X_Pos(x_pos), Y_Pos(y_pos), Width(width), Height(height), Screen_Buffer(screen_buffer), Screen_Width(screen_width)
{
}
void APanel::Draw()
{
    CHAR_INFO hor_symbol{};
    CHAR_INFO ver_symbol{};
    SPos hor_pos(1, 0, Screen_Width, Width - 2);
    SPos ver_pos(0, 1, Screen_Width, Height - 2);

    hor_symbol.Char.UnicodeChar = L'═';
    hor_symbol.Attributes = 0x1b;

    ver_symbol.Char.UnicodeChar = L'║';
    ver_symbol.Attributes = 0x1b;


    // 1. Горизонтальные линии
    // 1.1 Верхняя линия
    Draw_Line_Horizontal(Screen_Buffer, hor_pos, hor_symbol);

    // 1.2 Нижняя линия
    hor_pos.Y_Pos = Height - 1;
    Draw_Line_Horizontal(Screen_Buffer, hor_pos, hor_symbol);

    // 1.3 Средняя линия
    hor_symbol.Char.UnicodeChar = L'─';
    hor_pos.Y_Pos = Height - 3;
    Draw_Line_Horizontal(Screen_Buffer, hor_pos, hor_symbol);

    //===============================================

    // 2. Вертикальные линии
    // 2.1 Левая линия
    ver_pos.Y_Pos = 1;
    Draw_Line_Vertical(Screen_Buffer, ver_pos, ver_symbol);

    // 2.2 Правая линия
    ver_pos.X_Pos = Width - 1;
    Draw_Line_Vertical(Screen_Buffer, ver_pos, ver_symbol);

    // 2.3 Средняя линия
    ver_pos.X_Pos = (Width / 2) - 1;
    ver_pos.Len -= 2;
    Draw_Line_Vertical(Screen_Buffer, ver_pos, ver_symbol);
 
    

    //Draw_Line_Vertical(Screen_Buffer, pos, symbol);

    //Show_Colors(Screen_Buffer, pos, symbol);
}
