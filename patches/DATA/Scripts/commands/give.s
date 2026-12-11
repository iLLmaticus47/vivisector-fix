virtual_procedure give_exact
{
   get_objectdata "splayer_equip"
   pl.wavail  = 1
   pl.wavail |= 2
   pl.wavail |= 4
   pl.wavail |= 8
   pl.wavail |= 16
   pl.wavail |= 32
   pl.wavail |= 64
   pl.wavail |= 128
   pl.wavail |= 256
   pl.wavail |= 512
   pl.wavail |= 1024
   pl.wavail |= 2048
   pl.wavail |= 4096
   pl.wavail |= 8192
   pl.wavail |= 16384
   pl.wavail |= 32768
   pl.wavail |= 65536
   pl.wavail |= 131072

   pl.ammo0 = 200
   pl.ammo1 = 200
   pl.ammo2 = 100
   pl.ammo3 = 100
   pl.ammo4 = 50
   pl.ammo5 = 50
   pl.ammo6 = 150
   pl.ammo7 = 150
   pl.ammo8 = 250
   pl.ammo9 = 250
   pl.ammo10= 15
   pl.ammo11= 10
   pl.ammo12= 20
   pl.ammo13= 10
   pl.ammo14= 50
   pl.ammo15= 50
   pl.ammo16= 100
   pl.ammo17= 100
   pl.ammo18= 0
   set_objectdata "splayer_equip"
}


 gui_show_map=1
 gui_show_health=1
 gui_show_ammo=1
 gui_show_score=1
 gui_show_stats=1
 cross_type=1
 render_showweapon=1
 unlimited_ammo = 1  
// exec data\scripts\commands\giveall.s
 call give_exact


