procedure Render_Menu_SelectBox
{
   color_rgba _def_menu_text
   if (menu_subline = tmp_line) 
   {
      color_rgba _sel_bar_color
      //call render_box(-256, -2, 208, 18)
      call render_box(-278, -2, 198, 18)
      color_rgba _sel_menu_text
   }
}

procedure Render_Menu_Text(float align)
{
   if (align = 0) text_align 0
   if (align = 1) text_align 1
   if (align = 2) text_align 2
   textsize 12, 16
   if (menu_subline = tmp_line) printtext
   if (menu_subline!= tmp_line) printtextshadow
}

float ChangedKeyIndex

procedure run_controls_line(float keyptr)
{  
   push ax

//======== check mouse ==========
   local_x = mouse_pos_x - window.x
   local_y = mouse_pos_y - window.y
   dx = 0
   call CheckMouseInRectP(-200, 0, 400, 16)
   if (result)
   {
      menu_subline = tmp_line
      dx = 1
   }
   dx *= (mouse_keys & 1)
   if (dx)
   {
      ChangedKeyIndex = keyptr
      *keyptr = 255
      index = keyptr
      set_objectdata "waitkeyptr"
   }
//=============================//
   call Render_Menu_SelectBox

   call Render_Menu_Text(1)
   _call get_keyname(*keyptr)
   call Render_Menu_Text(0)

   window.y += 22
   tmp_line ++
   pop ax
}


procedure run_state_line
{  
   push ax
//======== check mouse ==========
   local_x = mouse_pos_x - window.x
   local_y = mouse_pos_y - window.y
   dx = 0
   call CheckMouseInRectP(-200, 0, 400, 16)
   if (result)
   {
      menu_subline = tmp_line
      dx = 1
   }
   result = 0
   if (dx=0) goto no_ch
   if (mouse_keys & 1)  result = 1
   if (mouse_keys & 2)  result =-1
:no_ch
//=============================//

   call Render_Menu_SelectBox

   call Render_Menu_Text(1)
   str_ax = state_text
   call Render_Menu_Text(0)
   str_ax state_cmd
   get_value
   ax += result
   if (ax>menu_state_max) ax=menu_state_min
   if (ax<menu_state_min) ax=menu_state_max
   set_value
   window.y += 22
   tmp_line ++
   pop ax
}



procedure run_state_slider
{
   push ax
   
   local_x = mouse_pos_x - window.x
   local_y = mouse_pos_y - window.y
   call CheckMouseInRectP(-200,  0, 400, 16)
   if (result)
      menu_subline = tmp_line

   call Render_Menu_SelectBox

   call Render_Menu_Text(1)

   str_ax state_cmd
   get_value
   stack9 = ax
   ax -= menu_state_min
   ax = ax / (menu_state_max - menu_state_min)
   stack8 = ax
   
   if (mouse_keys=0) 
      goto skip_ms
   call CheckMouseInRectP(0, 0, 128, 16)
   if (result=0)
      goto skip_ms
    
   ax = (local_x - 4) / 120
   if (ax<0) ax = 0
   if (ax>1) ax = 1
   ax = ax * (menu_state_max - menu_state_min)
   ax += menu_state_min
   set_value    

:skip_ms

   color_rgba _def_menu_text
   simpletexture "interface\slider.bmp"
   2drect 0,2,128,12
   render_pic

   simpletexture "interface\slider_bar.bmp"
   2drect 0,0,8,16
   2drect.x = stack8
   2drect.x *= 120
   2drect.x += 0
   render_pic

   window.y += 22
   tmp_line ++
   pop ax
}

procedure run_state_slider_text
{
   push ax
   
   local_x = mouse_pos_x - window.x
   local_y = mouse_pos_y - window.y
   call CheckMouseInRectP(-200,  0, 400, 16)
   if (result)
      menu_subline = tmp_line

   call Render_Menu_SelectBox

   call Render_Menu_Text(1)

   str_ax state_cmd
   get_value
   stack9 = ax
   ax -= menu_state_min
   ax = ax / (menu_state_max - menu_state_min)
   stack8 = ax
   
   if (mouse_keys=0) 
      goto skip_ms
   call CheckMouseInRectP(0, 0, 128, 16)
   if (result=0)
      goto skip_ms
    
   ax = (local_x - 4) / 120
   if (ax<0) ax = 0
   if (ax>1) ax = 1
   ax = ax * (menu_state_max - menu_state_min)
   ax += menu_state_min
   set_value    

:skip_ms
   window.x += 132
   ax = stack9
   stri "%d" 
   call Render_Menu_Text(0)
   window.x -= 132

   color_rgba _def_menu_text
   simpletexture "interface\slider.bmp"
   2drect 0,2,128,12
   render_pic

   simpletexture "interface\slider_bar.bmp"
   2drect 0,0,8,16
   2drect.x = stack8
   2drect.x *= 120
   2drect.x += 0
   render_pic

   window.y += 22
   tmp_line ++
   pop ax
}



procedure run_state_slider_vertical(float height)
{
   push ax
   
   local_x = mouse_pos_x - window.x
   local_y = mouse_pos_y - window.y

   str_ax state_cmd
   get_value
   stack9 = ax
   ax -= menu_state_min
   ax = ax / (menu_state_max - menu_state_min)
   stack8 = ax
   
   if (mouse_keys=0) 
      goto skip_ms
   call CheckMouseInRectP(0, 0, 16, 128)
   if (result=0)
      goto skip_ms
    
   ax = (local_y - 4) / 120
   if (ax<0) ax = 0
   if (ax>1) ax = 1
   ax = ax * (menu_state_max - menu_state_min)
   ax += menu_state_min
   set_value    

:skip_ms
   color_rgba _def_menu_text

//   window.x -= 61
//   window.y += 64
//125
//   simpletexture "interface\slider.bmp"
//   2drect 0, 2, 128, 12
//   2drect.angle = _pi2
//   render_pic

//   window.x += 61
//   window.y -= 64

//125
   simpletexture "interface\slider_bar.bmp"
   2drect 0, 0, 16, 16
   2drect.y = stack8
   2drect.y *= 120
   2drect.y -= 0
   2drect.angle = _pi2
   render_pic

   pop ax
}








float Options_Contols_Mode = 6
float OptionTextX = 296
//280
float OptionTextY = 34
float OptionFrameX = 32
float OptionFrameY = 160
float option_item_over = 0
float option_item_in   = 0
// 512

procedure CheckKeyLayoutChanged
{
   if (ChangedKeyIndex  = 0) exit
   if (*ChangedKeyIndex = 0) exit
   if (*ChangedKeyIndex = 255) exit

   bx = &controls.alpha
   bx ++
L:
   ax = &controls.omega
   if (bx = ax) { ChangedKeyIndex = 0; exit }

   if (ChangedKeyIndex != bx)
   {
      ax = *ChangedKeyIndex
      if (*bx = ax) 
      { 
         ChangedKeyIndex = 0
         *bx = 0
         exit 
      }
   }
   bx ++
   goto L

   ChangedKeyIndex = 0
}

procedure Menu_Options_Controls
{
   push ax
   window.x = OptionFrameX + OptionTextX
   window.y = OptionFrameY + OptionTextY

   call CheckKeyLayoutChanged

   if (Options_Contols_Mode = 6) call Menu_Options_Controls_Movement
   if (Options_Contols_Mode = 7) call Menu_Options_Controls_Weapon
   if (Options_Contols_Mode = 8) call Menu_Options_Controls_Misc

   local_x = mouse_pos_x
   local_y = mouse_pos_y

   option_item_in = 0
   simpletexture "TEXTURE_TEXT_PATH\action.tga"
   call Render_OptionCButton( 59, 28+96, 6)
   simpletexture "TEXTURE_TEXT_PATH\weapon.tga"
   call Render_OptionCButton(311, 28+96, 7)
   simpletexture "TEXTURE_TEXT_PATH\game2.tga"
   call Render_OptionCButton(570, 28+96, 8)
   if (option_item_in)
   {
      if (option_item_over = 0)
      {
         option_item_over = 1
//         sound Sound_Menu_Over
      }
   }
   if (option_item_in = 0) option_item_over = 0

   pop ax
}

procedure Menu_Options_Controls_Movement
{
   push ax

   tmp_line = 10

   call OPTIONMENU_TEXT_FORWARD
   call run_controls_line(&controls.forward)
   call OPTIONMENU_TEXT_BACKWARD
   call run_controls_line(&controls.backward)
   call OPTIONMENU_TEXT_STRAFELEFT
   call run_controls_line(&controls.sleft)
   call OPTIONMENU_TEXT_STRAFERIGHT
   call run_controls_line(&controls.sright)
   call OPTIONMENU_TEXT_TURNLEFT
   call run_controls_line(&controls.turnleft)
   call OPTIONMENU_TEXT_TURNRIGHT
   call run_controls_line(&controls.turnright)
   call OPTIONMENU_TEXT_WALKRUN
   call run_controls_line(&controls.run)
   call OPTIONMENU_TEXT_JUMP
   call run_controls_line(&controls.jump)
   call OPTIONMENU_TEXT_CROUCH
   call run_controls_line(&controls.crouch)
   call OPTIONMENU_TEXT_USE
   call run_controls_line(&controls.use)

   pop  ax
}

procedure Menu_Options_Controls_Weapon
{
   push ax

   tmp_line = 20

   call OPTIONMENU_TEXT_FIRE
   call run_controls_line(&controls.fire)
   call OPTIONMENU_TEXT_NEXTWEAPON
   call run_controls_line(&controls.wnext)
   call OPTIONMENU_TEXT_PREVWEAPON
   call run_controls_line(&controls.wprev)
   call OPTIONMENU_TEXT_LASTWEAPON
   call run_controls_line(&controls.lastused)

   window.y += 16   
   cx = 9
WP:
   bx = &WeaponTypeName0 + 9 - cx
   str_ptr bx
   str_bx = ": "
   _call strcat (&str_ax, &str_bx)
   call run_controls_line(&controls.weapon0+9-cx)
   loop WP

   pop ax
}


procedure Menu_Options_Controls_Misc
{
   push ax

   tmp_line = 35

   call OPTIONMENU_TEXT_ZOOM
   call run_controls_line(&controls.zoom)
   call OPTIONMENU_TEXT_ZOOMIN
   call run_controls_line(&controls.zoomin)
   call OPTIONMENU_TEXT_ZOOMOUT
   call run_controls_line(&controls.zoomout)

   window.y += 16
   call OPTIONMENU_TEXT_MAP
   call run_controls_line(&controls.map)
   call OPTIONMENU_TEXT_UPGRADE
   call run_controls_line(&controls.upgrade)
   call OPTIONMENU_TEXT_FLASH
   call run_controls_line(&controls.light)

   window.y += 16
   call OPTIONMENU_TEXT_QUICKSAVE
   call run_controls_line(&controls.qsave)
   call OPTIONMENU_TEXT_QUICKLOAD
   call run_controls_line(&controls.qload)
   call OPTIONMENU_TEXT_SCREENSHOT
   call run_controls_line(&controls.screenshot)

   pop ax
}

float temp_view
procedure Menu_Options_Video
{
   window.x = OptionFrameX + OptionTextX
   window.y = OptionFrameY + OptionTextY

   tmp_line = 50

   menu_state_min = 0;  menu_state_max = 10
   state_cmd = "@_sys_vmode"
   get_value   "@_sys_vmode"
   case 0;   state_text "640x480"
   case 1;   state_text "800x600"
   case 2;   state_text "1024x768"
   case 3;   state_text "1280x1024"
   case 4;   state_text "1600x1200"
   case 5;   state_text "1280x720"
   case 6;   state_text "1366x768"
   case 7;   state_text "1600x900"
   case 8;   state_text "1920x1080"
   case 9;   state_text "2560x1440"
   case 10;  state_text "3840x2160"
   call OPTIONMENU_TEXT_RESOLUTION
   call run_state_line


//   menu_state_min = 0;  menu_state_max = 1
//   state_cmd = "@_sys_cdepth"
//   get_value   "@_sys_cdepth"
//   call OPTIONMENU_STATE_16BIT
//   if (ax)
//      call OPTIONMENU_STATE_32BIT
//   call OPTIONMENU_TEXT_COLORDEPTH
//   call run_state_line


//   state_cmd = "@_sys_tdepth"
//   get_value   "@_sys_tdepth"
//   call OPTIONMENU_STATE_16BIT
//   if (ax)
//      call OPTIONMENU_STATE_32BIT
//   call OPTIONMENU_TEXT_TEXDEPTH
//   call run_state_line


//   menu_state_min = 0;  menu_state_max = 2
//   state_cmd = "@r.textures"
//   get_value   "@r.textures"
//   case 0; call OPTIONMENU_STATE_HIGH
//   case 1; call OPTIONMENU_STATE_MEDIUM
//   case 2; call OPTIONMENU_STATE_LOW
//   call OPTIONMENU_TEXT_TEXQUALITY
//   call run_state_line

   window.y += 14

   menu_state_min = 0;  menu_state_max = 255
   state_cmd = "@v.gamma"
   call OPTIONMENU_TEXT_BRIGHTNESS
   call run_state_slider

   window.y += 14

   menu_state_min = 0;  menu_state_max = 2
   state_cmd = "@_render_vfx"
   get_value   "@_render_vfx"
   case 0; call OPTIONMENU_STATE_LOW
   case 1; call OPTIONMENU_STATE_MEDIUM
   case 2; call OPTIONMENU_STATE_HIGH
   call OPTIONMENU_TEXT_VISUALFX
   call run_state_line

   menu_state_min = 0;  menu_state_max = 1
   state_cmd = "@r.gdetail"
   get_value   "@r.gdetail"
   case 0; call OPTIONMENU_STATE_LOW
//   case 1; call OPTIONMENU_STATE_MEDIUM
   case 1; call OPTIONMENU_STATE_HIGH
   call OPTIONMENU_TEXT_GEOMETRY
   call run_state_line
   get_value   "@r.gdetail"
   set_value   "@r.grass"
   get_value   "@r.gdetail"
   set_value "@r.friendlytex"

//   state_cmd = "@r.flares"
//   get_value   "@r.flares"
//   call OPTIONMENU_STATE_OFF
//   if (ax)
//      call OPTIONMENU_STATE_ON
//   call OPTIONMENU_TEXT_CORONAS
//   call run_state_line

   menu_state_min = 0;  menu_state_max = 2  
   state_cmd = "@r.shadows"
   get_value   "@r.shadows"
   case 0; call OPTIONMENU_STATE_LOW
   case 1; call OPTIONMENU_STATE_MEDIUM
   case 2; call OPTIONMENU_STATE_HIGH
   call OPTIONMENU_TEXT_SHADOWS
   call run_state_line
   menu_state_min = 0;  menu_state_max = 1

//   state_cmd = "@render_detail"
//   ax = render_detail
//   call OPTIONMENU_STATE_OFF
//   if (ax)
//      call OPTIONMENU_STATE_ON
//   call OPTIONMENU_TEXT_TEXDETAIL
//   call run_state_line

   menu_state_min = 0;  menu_state_max = 2  
   state_cmd = "@r.waterenvreflection"
   get_value   "@r.waterenvreflection"
   case 0; call OPTIONMENU_STATE_OFF
   case 1; call OPTIONMENU_STATE_SKY
   case 2; call OPTIONMENU_STATE_FULL
   call OPTIONMENU_TEXT_WATER
   call run_state_line

   get_value   "@r.viewkoef"
   temp_view = ax
   temp_view *= 100

   menu_state_min = 30;  menu_state_max = 100
   state_cmd = "@temp_view"
   call OPTIONMENU_TEXT_VIEWRANGE
   call run_state_slider

   temp_view /= 100
   ax = temp_view
   set_value   "@r.viewkoef"


   get_value   "@r.viewflorakoef"
   temp_view = ax
   temp_view *= 100

   menu_state_min = 5;  menu_state_max = 100
   state_cmd = "@temp_view"
   call OPTIONMENU_TEXT_VIEWFLORA
   call run_state_slider

   temp_view /= 100
   ax = temp_view
   set_value   "@r.viewflorakoef"


   menu_state_min = 15;  menu_state_max = 45
   state_cmd = "@hitfx_lifetime"
   call OPTIONMENU_TEXT_MARKS
   call run_state_slider

   window.y += 14

   menu_state_min = 1;  menu_state_max = 3
   state_cmd = "@_sys_forced_ps"
   get_value   "@_sys_forced_ps"
   case 1; call OPTIONMENU_STATE_LOW
   case 2; call OPTIONMENU_STATE_MEDIUM
   case 3; call OPTIONMENU_STATE_HIGH
   call OPTIONMENU_TEXT_SHADERMODEL
   call run_state_line

   menu_state_min = 0;  menu_state_max = 4
   state_cmd = "@r.anisotropic"
   get_value   "@r.anisotropic"
   ax = ax / 4
   set_value   "@r.anisotropic"
   case 0;   call OPTIONMENU_STATE_OFF
   case 1;   state_text "2x"
   case 2;   state_text "4x"
   case 3;   state_text "8x"
   case 4;   state_text "16x"
   call OPTIONMENU_TEXT_ANISOTROPIC
   call run_state_line
   get_value   "@r.anisotropic"
   ax = ax * 4
   set_value   "@r.anisotropic"

   menu_state_min = 1;  menu_state_max = 4
   state_cmd = "@_sys_antialiasing"
   get_value   "@_sys_antialiasing"
   ax = (ax / 2) + 1
   set_value   "@_sys_antialiasing"
   case 1;   call OPTIONMENU_STATE_OFF
   case 2;   state_text "2x"
   case 3;   state_text "4x"
   case 4;   state_text "6x"
   call OPTIONMENU_TEXT_ANTIALIASING
   call run_state_line
   get_value   "@_sys_antialiasing"
   ax = (ax-1) * 2
   set_value   "@_sys_antialiasing"
}


procedure Menu_Options_Audio
{
   window.x = OptionFrameX + OptionTextX
   window.y = OptionFrameY + OptionTextY

   tmp_line = 70

   menu_state_min = 0;  menu_state_max = 255
   state_cmd = "@audio_volume"
   call OPTIONMENU_TEXT_VOLUMEFX
   call run_state_slider

   menu_state_min = 0;  menu_state_max = 2
   state_cmd = "@_sys_adriver"
   get_value   "@_sys_adriver"
   case 0; call OPTIONMENU_STATE_NONE
   case 1; call OPTIONMENU_STATE_SOFTWARE
   case 2; call OPTIONMENU_STATE_EAX
   call OPTIONMENU_TEXT_AUDIO
   call run_state_line

   if (_sys_adriver = 2)
   {
      menu_state_min = 0;  menu_state_max = 1
      state_cmd = "@_sys_audio_reverb"
      get_value   "@_sys_audio_reverb"
      call OPTIONMENU_STATE_OFF
      if (ax)
         call OPTIONMENU_STATE_ON
      call OPTIONMENU_TEXT_AUDIOADVANCED
      call run_state_line
   }
   if (_sys_adriver != 2)
      window.y += 22

   window.y += 16
   menu_state_min = 0;  menu_state_max = 1
   state_cmd = "@r.subtitles"
   get_value   "@r.subtitles"
   call OPTIONMENU_STATE_OFF
   if (ax)
      call OPTIONMENU_STATE_ON
   call OPTIONMENU_TEXT_SUBTITLES
   call run_state_line
}


procedure Menu_Options_Game
{
   window.x = OptionFrameX + OptionTextX
   window.y = OptionFrameY + OptionTextY

   tmp_line = 80

   call OPTIONMENU_TEXT_CROSSHAIR
   color_rgba _def_menu_text
   text_align 2
   textsize 12, 16
   printtextshadow

   window.y += 22
   menu_state_min = 0;  menu_state_max = 255
   state_cmd = "@cross_alpha"
   call OPTIONMENU_TEXT_CROSSALPHA
   call run_state_slider_text

   menu_state_min = 0;  menu_state_max = 255
   state_cmd = "@cross_colorr"
   call OPTIONMENU_TEXT_CROSSCOLORR
   call run_state_slider_text

   menu_state_min = 0;  menu_state_max = 255
   state_cmd = "@cross_colorg"
   call OPTIONMENU_TEXT_CROSSCOLORG
   call run_state_slider_text

   menu_state_min = 0;  menu_state_max = 255
   state_cmd = "@cross_colorb"
   call OPTIONMENU_TEXT_CROSSCOLORB
   call run_state_slider_text

   window.y += 16
   menu_state_min = 0;  menu_state_max = 1
   state_cmd = "@auto_weapon_switch"
   get_value   "@auto_weapon_switch"
   call OPTIONMENU_STATE_OFF
   if (ax)
      call OPTIONMENU_STATE_ON
   call OPTIONMENU_TEXT_AUTOWEAPON
   call run_state_line

   window.y += 16

   menu_state_min = 0
   menu_state_max = 1  
   state_cmd = "@c.mousereverse"
   get_value   "@c.mousereverse"
   call OPTIONMENU_STATE_OFF
   if (ax)
      call OPTIONMENU_STATE_ON
   call OPTIONMENU_TEXT_MOUSEREV
   call run_state_line

   menu_state_min = 0
   menu_state_max = 4
   state_cmd = "@c.mousespeed"
   call OPTIONMENU_TEXT_MOUSESPEED
   call run_state_slider
}



procedure Render_OptionPButton(float x0, float y0, float mode)
{
   call CheckMouseInRectP(x0+34, y0, 182, 30)
   if (result) menu_subline = mode
   bx = result
   ax = mouse_keys & 1
   if (ax) menu_mouse_click = 1
   if (ax=0) result = 0

   2drect.x = x0
   2drect.y = y0
   2drect.w = 256
   2drect.h = 32
   color_rgba _def_button_color
   if (bx)                color_rgba _lit_button_color
   if (mode=MenuSettMode) color_rgba _sel_button_color
   render_pic
}

procedure Render_OptionCButton(float x0, float y0, float mode)
{
   color_rgba _def_button_color
   call CheckMouseInRectP(x0+16, y0+1, 96, 15)
   if (result) 
   {
      color_rgba _lit_button_color
      if (mouse_keys & 1) 
      {
         menu_mouse_click = 1
         Options_Contols_Mode = mode
      }
      menu_subline = mode
   }
   if (Options_Contols_Mode = mode) color_rgba _sel_button_color

   window.x = x0
   window.y = y0
   2drect 0, 0, 128, 16

   render_pic
}






procedure Menu_Options
{
   call PlayMenuVideo(MenuSettMode+6)
   call ShowMenuVideo

   call Render_MenuHaze

   call RenderMenu_Background
   call RenderMenu_SubBottom
   call RenderMenu_CaptionOptions
   if (MenuSettMode = 0)
      call RenderMenu_SubOptions

   call RenderMenu_Panel(OptionFrameX, OptionFrameY, 1)

   menu_subline = -1
   tmp_line = 0
   window.x = 0
   window.y = 0

   simpletexture "TEXTURE_TEXT_PATH\controls.tga"
   call Render_OptionPButton(20, 42, 0)
   if (result)
   {
      menu_subline = 0
      MenuSettMode = 0
   }

   simpletexture "TEXTURE_TEXT_PATH\video.tga"
   call Render_OptionPButton(278, 42, 1)
   if (result)
   {
      menu_subline = 0
      MenuSettMode = 1
   }
  
   simpletexture "TEXTURE_TEXT_PATH\audio.tga"
   call Render_OptionPButton(536, 42, 2)
   if (result)
   {
      menu_subline = 0
      MenuSettMode = 2
   }

   simpletexture "TEXTURE_TEXT_PATH\game.tga"
   call Render_OptionPButton(780, 42, 3)
   if (result)
   {
      menu_subline = 0
      MenuSettMode = 3
   }

   float exit_options
   exit_options = 0
   simpletexture "TEXTURE_TEXT_PATH\back.tga"
   call RenderMenu_NaviButton(0, 4)
   if (result)
   {
      call Reset_System_Settings
      MenuMainMode = 0
      menu_subline = 0
      exit_options = 1
   }
   if (MenuSettMode = 0)
   {

      simpletexture "TEXTURE_TEXT_PATH\reset.tga"
      call RenderMenu_NaviButton(1, 5)
      if (result)
      {
         call SetDefaultKeys
      }
   }

//================================//  
   call CheckSysSetEqual
//   if (result=0)
//     exit
   float apply_result = result

   if (result!=0)
   if (MenuSettMode != 0)
   {
      window.x = 0
      window.y = 0
      local_x = mouse_pos_x
      local_y = mouse_pos_y
      simpletexture "TEXTURE_TEXT_PATH\apply.tga"
      call RenderMenu_NaviButton(1, 5)
   }

   if (result)
   {
      if (apply_result=1) call Apply_System_Settings
      if (apply_result=2) call Apply_Audio_Settings
      exit_options = 1
   }
//================================//  


   if (MenuSettMode = 0) call Menu_Options_Controls
   if (MenuSettMode = 1) call Menu_Options_Video
   if (MenuSettMode = 2) call Menu_Options_Audio
   if (MenuSettMode = 3) call Menu_Options_Game
   if (menu_subline>9) menu_subline = -1
 
   call SoundMenu_OverClick
   call AnimateHint

   str_ax = ""
   if (HintText=0) call OPTIONSMENU_HINT_CONTROLS
   if (HintText=1) call OPTIONSMENU_HINT_VIDEO
   if (HintText=2) call OPTIONSMENU_HINT_AUDIO
   if (HintText=3) call OPTIONSMENU_HINT_GAME
   if (HintText=4) call MENU_HINT_BACK
   if (HintText=5) 
   {
      call OPTIONSMENU_HINT_APPLY
      if (MenuSettMode = 0)
         call OPTIONSMENU_HINT_RESET
   }
   if (HintText=6) call OPTIONSMENU_HINT_CONTROLS_ACTION
   if (HintText=7) call OPTIONSMENU_HINT_CONTROLS_WEAPONS
   if (HintText=8) call OPTIONSMENU_HINT_CONTROLS_GAME

   call Render_Hint(1)

   if (exit_options)
   {
      push mouse_pos_x
      push mouse_pos_y
      push window.x
      push window.y
      call SaveConfig
      show_mouse = 1
      pop window.y
      pop window.x
      pop mouse_pos_y
      pop mouse_pos_x
   }
}




procedure CheckSysSetEqual
{
   result = 0
   if (_sys_vmode     != sys_vmode)     result = 1
   if (_sys_cdepth    != sys_cdepth)    result = 1
   if (_sys_tdepth    != sys_tdepth)    result = 1
   if (_sys_forced_ps != sys_forced_ps) result = 1
   if (_sys_antialiasing != sys_antialiasing) result = 1
   if (_render_vfx != render_vfx)       result = 1

   if (_sys_adriver   != sys_adriver)   result = 2
   if (_sys_audio_reverb != sys_audio_reverb) result = 2
}

procedure Reset_System_Settings
{
   push ax
   get_value "@v.mode"
   sys_vmode = ax
   get_value "@v.sx"
   if (ax = 1280)
   {
      get_value "@v.sy"
      if (ax = 720) sys_vmode = 5
   }
   get_value "@v.sx"
   if (ax = 1366) sys_vmode = 6
   if (ax = 1600)
   {
      get_value "@v.sy"
      if (ax = 900) sys_vmode = 7
   }
   get_value "@v.sx"
   if (ax = 1920) sys_vmode = 8
   if (ax = 2560) sys_vmode = 9
   if (ax = 3840) sys_vmode = 10
   _sys_vmode = sys_vmode

   get_value "@r.32bitmode"
   sys_cdepth = ax
   _sys_cdepth = sys_cdepth

   get_value "@r.32bittextures"
   sys_tdepth = ax
   _sys_tdepth = sys_tdepth

   get_value "@r.forced_ps"
   sys_forced_ps = ax
   _sys_forced_ps = sys_forced_ps

   get_value "@r.antialiasing"
   sys_antialiasing = ax
   _sys_antialiasing = sys_antialiasing

   get_value "@render_vfx"
   render_vfx = ax
   _render_vfx = render_vfx

   get_value "@audio_driver"
   sys_adriver = ax
   _sys_adriver = sys_adriver

   get_value "@audio_reverb"
   sys_audio_reverb = ax
   _sys_audio_reverb = sys_audio_reverb
   pop ax
}


procedure Apply_System_Settings
{
   push ax
   if (_sys_vmode <= 4)
   {
      ax = _sys_vmode
      set_value "@v.mode"
   }
   if (_sys_vmode = 5)  { ax = 1280; set_value "@v.sx"; ax = 720;  set_value "@v.sy"; }
   if (_sys_vmode = 6)  { ax = 1366; set_value "@v.sx"; ax = 768;  set_value "@v.sy"; }
   if (_sys_vmode = 7)  { ax = 1600; set_value "@v.sx"; ax = 900;  set_value "@v.sy"; }
   if (_sys_vmode = 8)  { ax = 1920; set_value "@v.sx"; ax = 1080; set_value "@v.sy"; }
   if (_sys_vmode = 9)  { ax = 2560; set_value "@v.sx"; ax = 1440; set_value "@v.sy"; }
   if (_sys_vmode = 10) { ax = 3840; set_value "@v.sx"; ax = 2160; set_value "@v.sy"; }
   ax = _sys_cdepth
   set_value "@r.32bitmode"
   ax = _sys_tdepth
   set_value "@r.32bittextures"

   ax = _sys_forced_ps
   set_value "@r.forced_ps"
//   ax = 0
//   set_value "@r.postglow"
//   if (_sys_forced_ps > 1)
//   {
//      ax = 1
//      set_value "@r.postglow"
//   }

   ax = _sys_antialiasing
   set_value "@r.antialiasing"

   ax = _render_vfx
   set_value "@render_vfx"
 //  ax = 0
 //  set_value "@r.friendlytex"
   ax = _render_vfx
   if (ax > 1) 
   {
      ax = 1
   //   set_value "@r.friendlytex"
   }

   set_value "@r.phong"
   set_value "@r.environmental"
   set_value "@r.fur"

   if (_render_vfx > 1) 
   {
      ax = 1
      set_value "@r.postglow"
   }
   if (_render_vfx < 2) 
   {
      ax = 0
      set_value "@r.postglow"
   }

   call Reset_System_Settings
   command "v.restart"
   pop ax
}

procedure Apply_Audio_Settings
{
   push ax
   ax = _sys_adriver
   set_value "@audio_driver"

   ax = _sys_audio_reverb
   set_value "@audio_reverb"

   call Reset_System_Settings
   command "audio_restart"
   pop ax
}