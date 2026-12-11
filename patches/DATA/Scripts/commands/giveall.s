virtual_procedure give_all
{
   get_objectdata "splayer_equip"
   pl.wavail  = 1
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
   pl.ammo2 = 200
   pl.ammo3 = 200
   pl.ammo4 = 200
   pl.ammo5 = 200
   pl.ammo6 = 100
   pl.ammo7 = 100
   pl.ammo8 = 100
   pl.ammo9 = 100
   pl.ammo10= 100
   pl.ammo11= 100
   pl.ammo12= 100
   pl.ammo13= 100
   pl.ammo14= 100
   pl.ammo15= 100
   pl.ammo16= 100
   pl.ammo17= 100
   pl.ammo18= 0
   set_objectdata "splayer_equip"
}


call give_all