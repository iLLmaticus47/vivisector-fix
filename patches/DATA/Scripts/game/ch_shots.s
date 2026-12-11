procedure CalcChFireDirection
{
   _nv.x = vector.x - _nv.x
   _nv.y = vector.y - _nv.y
   _nv.z = vector.z - _nv.z
// + srand(ax)*32

   _call NormVector(&_nv.x, 1.0);

   ax = _nv.x
   _alpha = -atan2(_nv.z)
   ax = _nv.y
   bx = sqrt(_nv.x*_nv.x + _nv.z*_nv.z)
   _beta  = atan2(bx)
   
   call CalcRotateMatrix
}


float nv0.x;
float nv0.y;
float nv0.z;

float vector0.x;
float vector0.y;
float vector0.z;

procedure CalcChFireDirectionAngles
{
   nv0.x = vector.x - _nv.x
   nv0.y = vector.y - _nv.y
   nv0.z = vector.z - _nv.z

   _call NormVector(&nv0.x, 1.0);
   ax = nv0.x
   _alpha = -atan2(nv0.z)
   ax = nv0.y
   bx = sqrt(nv0.x*nv0.x + nv0.z*nv0.z)
   _beta  = atan2(bx);
}

procedure CalcDirectionAngles
{
   call CalcChFireDirection
   exit
   nv0.x = vector.x - _nv.x
   nv0.y = vector.y - _nv.y
   nv0.z = vector.z - _nv.z

   _call NormVector(&nv0.x, 1.0);
   ax = nv0.x
   _alpha = -atan2(nv0.z)
   ax = nv0.y
   bx = sqrt(nv0.x*nv0.x + nv0.z*nv0.z)
   _beta  = atan2(bx);
}

procedure CalcAngles
{
   nv0.x = vector.x - _nv.x
   nv0.y = vector.y - _nv.y
   nv0.z = vector.z - _nv.z

   _call NormVector(&nv0.x, 1.0);
   ax = nv0.x
   _alpha = -atan2(nv0.z)
   ax = nv0.y
   bx = sqrt(nv0.x*nv0.x + nv0.z*nv0.z)
   _beta  = atan2(bx);
}

procedure DistortAngles(float angle)
{
}

procedure MirrorVector
{
   _nv.x = 2*vector.x - _nv.x
   _nv.y = 2*vector.y - _nv.y
   _nv.z = 2*vector.z - _nv.z
}

procedure SpeedVector(float speedv)
{
   _nv.x = vector.x - _nv.x
   _nv.y = vector.y - _nv.y
   _nv.z = vector.z - _nv.z

   _call NormVector(&_nv.x, speedv);
}

procedure StoreVectors
{
   push vector.x
   push vector.y
   push vector.z
   push _nv.x
   push _nv.y
   push _nv.z
}

procedure RestoreVectors
{
   pop _nv.z
   pop _nv.y
   pop _nv.x
   pop vector.z
   pop vector.y
   pop vector.x
}

procedure SwapVectors
{
   vector0.x = vector.x
   vector0.y = vector.y
   vector0.z = vector.z
   vector.x = _nv.x
   vector.y = _nv.y
   vector.z = _nv.z
   _nv.x = vector0.x
   _nv.y = vector0.y
   _nv.z = vector0.z
}

procedure RandomizeVector(float rand_val)
{
   vector.x += srand(rand_val)
   vector.y += srand(rand_val)
   vector.z += srand(rand_val)
}

procedure RandomizeVectorNV(float rand_val)
{
   _nv.x += srand(rand_val)
   _nv.y += srand(rand_val)
   _nv.z += srand(rand_val)
}


procedure CalcBombDirection
{
   _nv.x = vector.x - _nv.x
   _nv.y = _nv.y - vector.y
   _nv.z = vector.z - _nv.z

   stack0 = sqrt(_nv.x*_nv.x + _nv.z*_nv.z); // planar dist;
   stack1 = 2000 + stack0/12     
   
   stack3 = stack0 / stack1; // fly time

   _nv.x += srand(128) * stack3
   _nv.y += srand(128) * stack3
   _nv.z += srand(128) * stack3

   if (stack3>20) exit
   stack2 = (_nv.y + 24*64*stack3*stack3) / stack3

   _call NormVector(&_nv.x, 1.0);
   ax = _nv.x
   _alpha = -atan2(_nv.z)
                
   _nv.x = sin(_alpha)*stack1;   
   _nv.y = stack2
   _nv.z = -cos(_alpha)*stack1;
}

procedure GetCharacterObjectPos(float obj)
{
   get_objectdata "character"
   vector.x = ch.pos.x
   vector.y = ch.pos.y
   vector.z = ch.pos.z

   push index
      _call CalcCharacterSkeleton

      index = obj;
      get_objectdata "model.object"
      vector.x += obj_data0
      vector.y += obj_data1
      vector.z += obj_data2
   pop index
}

procedure Fire_Prepare(float gun_fire)
{
   get_objectdata "character"
   vector.x = ch.pos.x
   vector.y = ch.pos.y
   vector.z = ch.pos.z

   _nv.x = ch.AttackTarget.x
   _nv.y = ch.AttackTarget.y
   _nv.z = ch.AttackTarget.z

   push index
      _call CalcCharacterSkeleton

      index = gun_fire;
      get_objectdata "model.object"
      vector.x += obj_data0
      vector.y += obj_data1
      vector.z += obj_data2
   pop index
}

procedure Shot_Prepare(float gun, float gun_fire)
{
   get_objectdata "character"
   vector.x = ch.pos.x
   vector.y = ch.pos.y
   vector.z = ch.pos.z

   _nv.x = ch.pos.x
   _nv.y = ch.pos.y
   _nv.z = ch.pos.z

   push index
      _call CalcCharacterSkeleton
      index = gun;
      get_objectdata "model.object"
      _nv.x += obj_data0
      _nv.y += obj_data1
      _nv.z += obj_data2

      index = gun_fire;
      get_objectdata "model.object"
      vector.x += obj_data0
      vector.y += obj_data1
      vector.z += obj_data2
   pop index
}



procedure Ch_Jaguar_Fire
{
   if (ch.ftime<0.5)
   {
      sound Sound_Jaguar_Fire1
   }

   _nv.y -= 170
//200
   call CalcChFireDirection

   _alpha = _alpha + sin(ch.ftime*4)*0.25

   call MakeFlame(1200)
}
procedure Ch_Jaguar_Fire2
{
   if (ch.ftime<0.5)
   {
      sound Sound_Jaguar_Fire2
   }

   _nv.y -= 170
//200
   call CalcChFireDirection

   _alpha = _alpha + sin(ch.ftime*4)*0.25

   call MakeFlame(1200)
}


procedure Character_Flame(float ch_f_speed)
{
   get_objectdata "zerodata"

   gfxobj.pos.x = vector.x + srand(16)
   gfxobj.pos.y = vector.y + srand(16)
   gfxobj.pos.z = vector.z + srand(16)

   gfxobj.speed.x = _nv.x
   gfxobj.speed.y = _nv.y
   gfxobj.speed.z = _nv.z

   _call ScaleVector(&gfxobj.speed.x, ch_f_speed)

   gfxobj.timelimit = 600 + rrand(400)
   gfxobj.xsize = 1
   gfxobj.ysize = 1
   gfxobj.zsize = 1

   srand 0, 3
   gfxobj.gamma = ax
   srand 0, 12
   gfxobj.aspeed.z = ax
   gfxobj.flags = 1+8

   str "gfx_flame"
   _call AddGFXObject
}


procedure MakeFlame(float makef_speed)
{
   call CalcRotateMatrix

cx = 4
L:
   call Character_Flame(makef_speed)
loop L

   if (Timer5Hz)
   {
      rand 4, 8  
      gfxobj.xsize = ax
      gfxobj.ysize = ax
      gfxobj.zsize = ax
      str "game_flamedamage"
      _call AddGFXObject
   }   

   if (Timer5Hz)
   {
     _call NormVector(&_nv.x, 800)
      parentspeed.x = _nv.x
      parentspeed.y = _nv.y
      parentspeed.z = _nv.z
      globalparentspeed.x = _nv.x
      globalparentspeed.y = _nv.y
      globalparentspeed.z = _nv.z

      create_gfx GFX_FlameHotAir
   }
}
procedure MakeFlame_MBeast(float makef_speed)
{
   call CalcRotateMatrix

cx = 4
L:
   call Character_Flame(makef_speed)
loop L

   if (Timer5Hz)
   {
      rand 4, 8  
      gfxobj.xsize = ax
      gfxobj.ysize = ax
      gfxobj.zsize = ax
      str "mbeast_flamedamage"
      _call AddGFXObject
   }   

   if (Timer5Hz)
   {
     _call NormVector(&_nv.x, 800)
      parentspeed.x = _nv.x
      parentspeed.y = _nv.y
      parentspeed.z = _nv.z
      globalparentspeed.x = _nv.x
      globalparentspeed.y = _nv.y
      globalparentspeed.z = _nv.z

      create_gfx GFX_FlameHotAir
   }
}


procedure Ch_Lion_Fire
{
   call Fire_Prepare(LION_FIRE)

   call CalcChFireDirection

   get_objectdata "zerodata"
   gfxobj.alpha = _alpha
   gfxobj.beta  = _beta

   gfxobj.pos.x = vector.x
   gfxobj.pos.y = vector.y
   gfxobj.pos.z = vector.z

   gfxobj.speed.x = _nv.x
   gfxobj.speed.y = _nv.y
   gfxobj.speed.z = _nv.z

   _call Get_GFX_Id
   gfxobj.id = result
   gfxobj.timelimit = 5000
   gfxobj.xsize = 1 
   gfxobj.ysize = 1 
   gfxobj.zsize = 1 
   gfxobj.flags = 1 

//   gfxobj.aspeed.x = srand(12)
//   gfxobj.aspeed.y = srand(12)
//   gfxobj.aspeed.z = srand(12)

   _call ScaleVector(&gfxobj.speed.x, 3000)
   str "game_fireball"
   _call AddGameObject
}

procedure Ch_MBeast_Plasma_Shot
{
   sound Sound_MBeast_Fire_Plasma

   call CalcChFireDirection

   get_objectdata "zerodata"
   gfxobj.alpha = _alpha
   gfxobj.beta  = _beta

   gfxobj.pos.x = vector.x
   gfxobj.pos.y = vector.y
   gfxobj.pos.z = vector.z

   gfxobj.speed.x = _nv.x
   gfxobj.speed.y = _nv.y
   gfxobj.speed.z = _nv.z

   _call Get_GFX_Id
   gfxobj.id = result
   gfxobj.timelimit = 8000
   gfxobj.xsize = 1.5 
   gfxobj.ysize = 1.5 
   gfxobj.zsize = 1.5 
   gfxobj.flags = 1+8 

   _call ScaleVector(&gfxobj.speed.x, 6000)
   str "game_mbeast_fireball"
   _call AddGameObject
}

procedure Ch_Gorilla_Shot
{
   call Fire_Prepare(19) // gun_fire

   nv0.x = vector.x - _nv.x
   nv0.y = _nv.y - vector.y
   nv0.z = vector.z - _nv.z

   stack0 = sqrt(nv0.x*nv0.x + nv0.z*nv0.z); // planar dist;
   ax = stack0/8
   call RandomizeVectorNV(ax)

   call CalcBombDirection
   if (stack3>20) exit
  
   get_objectdata "zerodata"
   gfxobj.alpha = _alpha
   gfxobj.beta  = _beta

   gfxobj.pos.x = vector.x
   gfxobj.pos.y = vector.y
   gfxobj.pos.z = vector.z

   gfxobj.speed.x = _nv.x
   gfxobj.speed.y = _nv.y
   gfxobj.speed.z = _nv.z

   gfxobj.aspeed.x = srand(4)
   gfxobj.aspeed.y = srand(4)
   gfxobj.aspeed.z = srand(4)

   _call Get_GFX_Id
   gfxobj.id = result
   gfxobj.timelimit = stack3*1000 + 2000
   gfxobj.xsize = 1 
   gfxobj.ysize = 1 
   gfxobj.zsize = 1 

   str "game_agrenade"
   _call AddGameObject
}

procedure Ch_Gorilla_Fire
{
   call Shot_Prepare(18, 19) 
   call CalcDirectionAngles

   get_objectdata "zerodata"
   gfxobj.alpha = _alpha
   gfxobj.beta  = _beta

   gfxobj.pos.x = vector.x
   gfxobj.pos.y = vector.y
   gfxobj.pos.z = vector.z

   gfxobj.aspeed.x = srand(4)
   gfxobj.aspeed.y = srand(4)
   gfxobj.aspeed.z = srand(4)

   str "game_gorilla_smoke"
   _call AddGameObject

   gfxobj.aspeed.x = 0
   gfxobj.aspeed.y = 0
   gfxobj.aspeed.z = 0

   str "game_gorilla_fire"
   _call AddGameObject
}


procedure Ch_Bombear_Shot
{
   call Fire_Prepare(22)
   call RandomizeVectorNV(128)
   call MakeShot_Howitzer
}

procedure Ch_Bombear_Fire
{
   call Fire_Prepare(22)
//   sound Sound_Howitzer_Fire
   sound Sound_Bombear_Fire
   call MakeFlash_Howitzer
}




procedure Fire_Make(float weapon_type)
{
   call CalcDirectionAngles

   get_objectdata "zerodata"
   gfxobj.alpha = _alpha
   gfxobj.beta  = _beta

   gfxobj.pos.x = vector.x
   gfxobj.pos.y = vector.y
   gfxobj.pos.z = vector.z

   gfxobj.flags = 1

   if (weapon_type = wtype_gauss) { str "game_gaussfire"; _call AddGameObject }
   if (weapon_type = wtype_m60)   { str "game_m60fire"; _call AddGameObject }
   if (weapon_type = wtype_m16)   { str "game_m16fire"; _call AddGameObject }
   if (weapon_type = wtype_pistol) { str "game_m16fire"; _call AddGameObject }
}

procedure Shot_Make(float w_type)
{
   push index
     call AddChShells(w_type, _nv.x, _nv.y, _nv.z, -ch.alpha, 0);
   pop index

   get_objectdata "character"
   _nv.x = ch.AttackTarget.x
   _nv.y = ch.AttackTarget.y
   _nv.z = ch.AttackTarget.z

   push index
      call SERVER_Do_TraceChShots(w_type);
   pop  index
}

procedure Shot_Direct_Make(float w_type)
{
   push index
     call AddChShells(w_type, _nv.x, _nv.y, _nv.z, -ch.alpha, 0);
   pop index

   call MirrorVector

   push index
      call SERVER_Do_TraceChShots(w_type);
   pop  index
}



//
// =========== HumAnimals ==============
//
procedure Emitted_MakeFire_Tesla
{
   sound Sound_WeaponFire_Tesla

   ax = ch.FireDistortion
   call CalcChFireDirection
 
   get_objectdata "zerodata"

   gfxobj.alpha = _alpha
   gfxobj.beta  = _beta

   gfxobj.pos.x = vector.x
   gfxobj.pos.y = vector.y
   gfxobj.pos.z = vector.z

   gfxobj.speed.x = _nv.x
   gfxobj.speed.y = _nv.y
   gfxobj.speed.z = _nv.z

   gfxobj.aspeed.x = 0
   gfxobj.aspeed.y = 0
   gfxobj.aspeed.z = 30

   _call Get_GFX_Id
   gfxobj.id = result
   gfxobj.timelimit = 5000
   gfxobj.xsize = 1 
   gfxobj.ysize = 1 
   gfxobj.zsize = 1 
   gfxobj.flags = 1
   gfxobj.owner = dm_owner

   srand 0, 600
   ax = ax + 3500
   _call ScaleVector(&gfxobj.speed.x, ax)
   str "game_tesla"
   _call AddGameObject

   gfxobj.speed.x = 0
   gfxobj.speed.y = 0
   gfxobj.speed.z = 0

   str "game_tesla_fire"
   _call AddGameObject
}

procedure Ch_Tesla_Fire
{
}


procedure Ch_HHyena_Fire
{
//   call Fire_Prepare(12)
//   call Emitted_MakeFire_Bazooka
//exit
   get_objectdata "character"
   _nv.x = ch.AttackTarget.x
   _nv.y = ch.AttackTarget.y
   _nv.z = ch.AttackTarget.z
   call RandomizeVectorNV(32)
   
   vector.x = ch.pos.x
   vector.y = ch.pos.y
   vector.z = ch.pos.z

   dm_owner = index
//ch.id

   push index
      _call CalcCharacterSkeleton
      index = 12; // gun_fire
      get_objectdata "model.object"
      // vector << pos gun_fire
      vector.x += obj_data0
      vector.y += obj_data1
      vector.z += obj_data2
   pop index

   sound Sound_WeaponFire_Tesla

   ax = ch.FireDistortion
   call CalcChFireDirection
 
   get_objectdata "zerodata"

   gfxobj.alpha = _alpha
   gfxobj.beta  = _beta

   gfxobj.pos.x = vector.x
   gfxobj.pos.y = vector.y
   gfxobj.pos.z = vector.z

   gfxobj.speed.x = _nv.x
   gfxobj.speed.y = _nv.y
   gfxobj.speed.z = _nv.z

   gfxobj.aspeed.x = 0
   gfxobj.aspeed.y = 0
   gfxobj.aspeed.z = 30

   _call Get_GFX_Id
   gfxobj.id = result
   gfxobj.timelimit = 5000
   gfxobj.xsize = 1 
   gfxobj.ysize = 1 
   gfxobj.zsize = 1 
   gfxobj.flags = 1
   gfxobj.owner = dm_owner

   srand 0, 600
   ax = ax + 3500
   _call ScaleVector(&gfxobj.speed.x, ax)
   str "game_tesla"
   _call AddGameObject

   gfxobj.speed.x = 0
   gfxobj.speed.y = 0
   gfxobj.speed.z = 0

   str "game_tesla_fire"
   _call AddGameObject
}



procedure Ch_HRam_Fire
{
   get_objectdata "character"
   vector.x = ch.pos.x
   vector.y = ch.pos.y
   vector.z = ch.pos.z

   _nv.x = ch.pos.x
   _nv.y = ch.pos.y
   _nv.z = ch.pos.z

   push index
      _call CalcCharacterSkeleton
      index = 11; // gun
      get_objectdata "model.object"
      // vector << pos gun
      vector.x += obj_data0
      vector.y += obj_data1
      vector.z += obj_data2


      index = 12; // gun_fire
      get_objectdata "model.object"
      // _nv << pos gun_fire
      _nv.x += obj_data0
      _nv.y += obj_data1
      _nv.z += obj_data2
      nv0.x = _nv.x
      nv0.y = _nv.y
      nv0.z = _nv.z
   pop index

   call CalcChFireDirection

   get_objectdata "zerodata"
   gfxobj.alpha = _alpha
   gfxobj.beta  = _beta

   gfxobj.pos.x = nv0.x
   gfxobj.pos.y = nv0.y
   gfxobj.pos.z = nv0.z

   gfxobj.speed.x = _nv.x
   gfxobj.speed.y = _nv.y
   gfxobj.speed.z = _nv.z

   gfxobj.aspeed.x = 0
   gfxobj.aspeed.y = 0
   gfxobj.aspeed.z = 0

   gfxobj.flags = 1

   str "game_shotgun"
   _call AddGameObject

   gfxobj.speed.x = 0
   gfxobj.speed.y = 0
   gfxobj.speed.z = 0

   str "game_shotgun_smoke"
   _call AddGameObject
}

procedure Ch_HRam_Shot
{
   get_objectdata "character"
   vector.x = ch.pos.x
   vector.y = ch.pos.y
   vector.z = ch.pos.z

   _nv.x = ch.pos.x
   _nv.y = ch.pos.y
   _nv.z = ch.pos.z

   push index
      _call CalcCharacterSkeleton
      index = 11; // gun
      get_objectdata "model.object"
      // _nv << pos gun
      _nv.x += obj_data0
      _nv.y += obj_data1
      _nv.z += obj_data2

      index = 12; // gun_fire
      get_objectdata "model.object"
      // vector << pos gun_fire
      vector.x += obj_data0
      vector.y += obj_data1
      vector.z += obj_data2
   pop index

   push index
     call AddChShells(wtype_shotgun, _nv.x, _nv.y, _nv.z, -ch.alpha, 0);
   pop index

   sound Sound_WeaponFire_Shotgun

   get_objectdata "character"
   _nv.x = ch.AttackTarget.x
   _nv.y = ch.AttackTarget.y
   _nv.z = ch.AttackTarget.z

   push index
      call SERVER_Do_TraceChShots(wtype_shotgun);
   pop  index
}

procedure Ch_ShotGun_Fire
{
   call Fire_Make(wtype_m16)
}

procedure Ch_ShotGun_Shot
{
   sound Sound_WeaponFire_ShotGun
   call Shot_Make(wtype_shotgun)
}

procedure Ch_ShotGun_Shot_Direct
{
   sound Sound_WeaponFire_ShotGun
   call Shot_Direct_Make(wtype_shotgun)
}







procedure Ch_Gauss_Fire
{
   call Fire_Make(wtype_gauss)
}

procedure Ch_Gauss_Shot
{
   sound Sound_WeaponFire_Gauss
   call Shot_Make(wtype_gauss)
}

procedure Ch_Gauss_Shot_Direct
{
   sound Sound_WeaponFire_Gauss
   call Shot_Direct_Make(wtype_gauss)
}










procedure Ch_M60_Fire
{
   call Fire_Make(wtype_m60)
}

procedure Ch_M60_Shot
{
   sound Sound_WeaponFire_M60
   call Shot_Make(wtype_m60)
}

procedure Ch_M60_Shot_Direct
{
   sound Sound_WeaponFire_M60
   call Shot_Direct_Make(wtype_m60)
}




procedure Ch_Helex_Fire
{
   call Fire_Make(wtype_m16)
}

procedure Ch_Helex_Shot
{
   sound Sound_WeaponFire_HelixCannon
   call Shot_Make(wtype_gauss)
}

procedure Ch_Helex_Shot_Direct
{
   sound Sound_WeaponFire_HelixCannon
   call Shot_Direct_Make(wtype_gauss)
}





procedure Ch_M16Silent_Fire
{
//   str "game_m16fire"
//   call Fire_Make
}

procedure Ch_M16Silent_Shot
{
   sound Sound_WeaponFire_M16Silent
   call Shot_Make(wtype_m16silent)
}

procedure Ch_M16Silent_Shot_Direct
{
   sound Sound_WeaponFire_M16Silent
   call Shot_Direct_Make(wtype_m16silent)
}





procedure Ch_Pistol_Fire
{
   call Fire_Make(wtype_pistol)
}

procedure Ch_Pistol_Shot
{
//   sound Sound_WeaponFire_Pistol
   call Shot_Make(wtype_pistol)
}

procedure Ch_Pistol_Shot_Direct
{
//   sound Sound_WeaponFire_Pistol
   call Shot_Direct_Make(wtype_pistol)
}





procedure Ch_M16_Fire
{
   call Fire_Make(wtype_m16)
}

procedure Ch_M16_Shot
{
//   sound Sound_WeaponFire_M16
   call Shot_Make(wtype_m16)
}

procedure Ch_M16_Shot_Direct
{
//   sound Sound_WeaponFire_M16
   call Shot_Direct_Make(wtype_m16)
}

procedure Ch_M16_Shot_Sound
{
   ax = index
   ax = ax - int(ax / 2) * 2
   case 0, 1
     sound Sound_WeaponFire_M16
   case 1, 2
     sound Sound_WeaponFire_M162
}



procedure Ch_Sniper_Fire
{
//   call Fire_Make(wtype_m16)
}

procedure Ch_Sniper_Shot
{
   sound Sound_WeaponFire_Sniper
   call Shot_Make(wtype_sniper)
}

procedure Ch_Sniper_Shot_Direct
{
   sound Sound_WeaponFire_Sniper
   call Shot_Direct_Make(wtype_sniper)
}



procedure Ch_Minigun_Fire
{
   call CalcDirectionAngles

   get_objectdata "zerodata"
   gfxobj.alpha = _alpha
   gfxobj.beta  = _beta

   gfxobj.pos.x = vector.x
   gfxobj.pos.y = vector.y
   gfxobj.pos.z = vector.z

   gfxobj.flags = 1

   str "game_minigunfire"
   _call AddGameObject
}

procedure Ch_Minigun_Shot
{
   sound Sound_WeaponFire_Minigun

   get_objectdata "character"
   _nv.x = ch.AttackTarget.x
   _nv.y = ch.AttackTarget.y
   _nv.z = ch.AttackTarget.z
   call RandomizeVectorNV(64)
   call Emitted_MakeFire_M60_Target(0.3)
}

procedure Ch_Minigun_Shot_Direct
{
   sound Sound_WeaponFire_Minigun

   call RandomizeVectorNV(48)
   call Emitted_MakeFire_M60_Target(0.3)
//   call Shot_Direct_Make(wtype_m60)
}




procedure Ch_BullMinigun_Fire
{
   call CalcDirectionAngles

   get_objectdata "zerodata"
   gfxobj.alpha = _alpha
   gfxobj.beta  = _beta

   gfxobj.pos.x = vector.x
   gfxobj.pos.y = vector.y
   gfxobj.pos.z = vector.z

   gfxobj.flags = 1

   str "game_minigunfire"
   _call AddGameObject
}

procedure Ch_BullMinigun_Shot
{
   sound Sound_WeaponFire_BullMiniGun

   get_objectdata "character"
   _nv.x = ch.AttackTarget.x
   _nv.y = ch.AttackTarget.y
   _nv.z = ch.AttackTarget.z
   call RandomizeVectorNV(128)
   call Emitted_MakeFire_M60_Target(0.3)
}

procedure Ch_BullMinigun_Shot_Direct
{
   sound Sound_WeaponFire_BullMiniGun
   call Emitted_MakeFire_M60_Target(0.3)

   call RandomizeVectorNV(256)
//   call Shot_Direct_Make(wtype_m60)


}



procedure Ch_BullCannon_Fire
{
}

procedure Ch_BullCannon_Shot
{
   sound Sound_WeaponFire_BullBazook
   get_objectdata "character"
   _nv.x = ch.AttackTarget.x
   _nv.y = ch.AttackTarget.y
   _nv.z = ch.AttackTarget.z
   call RandomizeVectorNV(128)
   call MakeShot_BullCannon
}

procedure Ch_BullCannon_Shot_Direct
{
}





procedure Ch_Tiger_Fire
{
   get_objectdata "character"
   vector.x = ch.pos.x
   vector.y = ch.pos.y
   vector.z = ch.pos.z

   _nv.x = ch.pos.x
   _nv.y = ch.pos.y
   _nv.z = ch.pos.z

   push index
      _call CalcCharacterSkeleton
      index = 11; // gun
      get_objectdata "model.object"
      // vector << pos gun
      vector.x += obj_data0
      vector.y += obj_data1
      vector.z += obj_data2


      index = 12; // gun_fire
      get_objectdata "model.object"
      // _nv << pos gun_fire
      _nv.x += obj_data0
      _nv.y += obj_data1
      _nv.z += obj_data2
      nv0.x = _nv.x
      nv0.y = _nv.y
      nv0.z = _nv.z
   pop index

   call CalcChFireDirection

   get_objectdata "zerodata"
   gfxobj.alpha = _alpha
   gfxobj.beta  = _beta

   gfxobj.pos.x = nv0.x
   gfxobj.pos.y = nv0.y
   gfxobj.pos.z = nv0.z

   gfxobj.speed.x = _nv.x
   gfxobj.speed.y = _nv.y
   gfxobj.speed.z = _nv.z

   gfxobj.aspeed.x = 0
   gfxobj.aspeed.y = 0
   gfxobj.aspeed.z = 0

   gfxobj.flags = 1

   str "game_shotgun"
   _call AddGameObject

   gfxobj.speed.x = 0
   gfxobj.speed.y = 0
   gfxobj.speed.z = 0

   str "game_shotgun_smoke"
   _call AddGameObject
}







procedure Character_Fire(float ch_shot_param)
{
//str "CH_Fire"
//_call AddMessage

   get_objectdata "character"
   ch_damage_mask = ch.damagemask
   if (ch.type = ctype_Gorilla) { call Ch_Gorilla_Fire; exit }

   _call check_attack_aiming
   if (result < 0.5)
   {
//      str "check_attack_aiming fire"
//    _call AddMessage

     exit
   }

   if (ch.type = ctype_Jaguar)  
   {
      call Fire_Prepare(JAGUAR_FIRE) 
      if (ch_shot_param = 0)
         call Ch_Jaguar_Fire; 
      if (ch_shot_param = 1)
         call Ch_Jaguar_Fire2; 
      exit 
   }
   if (ch.type = ctype_Lion)    { call Ch_Lion_Fire; exit }
   if (ch.type = ctype_Bombear) { call Ch_Bombear_Fire; exit }
   if (ch.type = ctype_HHyena)  { call Ch_HHyena_Fire; exit }
   if (ch.type = ctype_HRam)    { call Ch_HRam_Fire; exit }

   if (ch.type = ctype_HLeopard)
   { 
      call Shot_Prepare(LEOPARD_GUN, LEOPARD_GUN_FIRE)
      call Ch_M60_Fire
      exit
   }

   if (ch.type = ctype_BWolf)
   { 
      call Shot_Prepare(11, 12)
      call Ch_Gauss_Fire
      exit
   }

   if (ch.type = ctype_WWolf)
   { 
      call Shot_Prepare(11, 12)
      call Ch_Gauss_Fire
      exit
   }

   if (ch.type = ctype_Helex) 
   {
      if (ch_shot_param = 0)
      {
         call Shot_Prepare(HELIX_GUN2, HELIX_GUN_FIRE2)
         call Ch_Helex_Fire
      }

      if (ch_shot_param = 1)
      {
         ax = ch_damage_mask & ChDamage4 
         if (ax=0)
         {
            call Shot_Prepare(HELIX_GUN1, HELIX_GUN_FIRE1)
            call Ch_Helex_Fire
         }
      }
      exit
   }

   if (ch.type = ctype_Tiger)
   { 
      call Fire_Prepare(12)
      call MakeFlash_Bazooka
      exit
   }

   if (ch.type = ctype_IGuard) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Fire
      exit
   }

   if (ch.type = ctype_IGuard_Sniper) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_Sniper_Fire
      exit
   }

   if (ch.type = ctype_ITracker) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16Silent_Fire
      exit
   }

   if (ch.type = ctype_Medic_M) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Fire
      exit
   }

   if (ch.type = ctype_Medic2_M) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Fire
      exit
   }

   if (ch.type = ctype_Medic3_M) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Fire
      exit
   }

   if (ch.type = ctype_Soldier_1) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Fire
      exit
   }

   if (ch.type = ctype_Soldier_2) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Fire
      exit
   }

   if (ch.type = ctype_Soldier_3) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Fire
      exit
   }

   if (ch.type = ctype_Lion_leader)
   {
      call Shot_Prepare(62, 63)
      call Ch_M60_Fire
      exit
   }

   if (ch.type = ctype_Bull)
   {
      call Shot_Prepare(BULL_GUN1, BULL_GUN_FIRE1)
      call Ch_BullMinigun_Fire
      exit
   }

   if (ch.type = ctype_MBeast)
   {
      call Fire_Prepare(MBEAST_GUN_FIRE2) 
      sound Sound_MBeast_Fire_Flame
      //_nv.y -= 100
      call CalcChFireDirection
      _alpha = _alpha + sin(ch.ftime*6)*0.10
      call MakeFlame_MBeast(2500)

      exit
   }

   if (ch.type = ctype_MBeast_Metal)
   {
      call Fire_Prepare(MBEAST_GUN_FIRE2) 
      sound Sound_MBeast_Fire_Flame
      //_nv.y -= 100
      call CalcChFireDirection
      _alpha = _alpha + sin(ch.ftime*6)*0.10
      call MakeFlame_MBeast(2500)

      exit
   }

   if (ch.type = ctype_MBeast_Front)
   {
      call Fire_Prepare(MBEAST_FRONT_GUN) 
      sound Sound_MBeast_Fire_Flame
      //_nv.y -= 100
      call CalcChFireDirection
      _alpha = _alpha + sin(ch.ftime*6)*0.10
      call MakeFlame_MBeast(2500)

      exit
   }

   if (ch.type = ctype_DogRobot)
   {
      if (ch_shot_param = 0)
      {
         call Fire_Prepare(DOGROBOT_NOZZLE_L1)
         nv0.x = vector.x
         nv0.y = vector.y
         nv0.z = vector.z
         call Shot_Prepare(DOGROBOT_GUN1, DOGROBOT_GUN_FIRE1)
         call DogRobot_Flame(1000, nv0.x, nv0.y, nv0.z)
         call Fire_Prepare(DOGROBOT_NOZZLE_L2)
         nv0.x = vector.x
         nv0.y = vector.y
         nv0.z = vector.z
         call Shot_Prepare(DOGROBOT_GUN1, DOGROBOT_GUN_FIRE1)
         call DogRobot_Flame(1000, nv0.x, nv0.y, nv0.z)
         call Fire_Prepare(DOGROBOT_NOZZLE_L3)
         nv0.x = vector.x
         nv0.y = vector.y
         nv0.z = vector.z
         call Shot_Prepare(DOGROBOT_GUN1, DOGROBOT_GUN_FIRE1)
         call DogRobot_Flame(1000, nv0.x, nv0.y, nv0.z)
      }

      if (ch_shot_param = 1)
      {
         call Fire_Prepare(DOGROBOT_NOZZLE_R1)
         nv0.x = vector.x
         nv0.y = vector.y
         nv0.z = vector.z
         call Shot_Prepare(DOGROBOT_GUN2, DOGROBOT_GUN_FIRE2)
         call DogRobot_Flame(1000, nv0.x, nv0.y, nv0.z)
         call Fire_Prepare(DOGROBOT_NOZZLE_R2)
         nv0.x = vector.x
         nv0.y = vector.y
         nv0.z = vector.z
         call Shot_Prepare(DOGROBOT_GUN2, DOGROBOT_GUN_FIRE2)
         call DogRobot_Flame(1000, nv0.x, nv0.y, nv0.z)
         call Fire_Prepare(DOGROBOT_NOZZLE_R3)
         nv0.x = vector.x
         nv0.y = vector.y
         nv0.z = vector.z
         call Shot_Prepare(DOGROBOT_GUN2, DOGROBOT_GUN_FIRE2)
         call DogRobot_Flame(1000, nv0.x, nv0.y, nv0.z)
      }

      if (ch_shot_param = 2)
      {
         call Fire_Prepare(MBEAST_GUN_FIRE2) 
         _nv.y -= 100
         call CalcChFireDirection
         _alpha = _alpha + sin(ch.ftime*6)*0.10
         call MakeFlame(2500)
      }
      exit
   }

   if (ch.type = ctype_Malica) 
   {
      call Shot_Prepare(62, 63) 
      call Ch_M16_Fire
      exit
   }

   if (ch.type = ctype_Kurt) 
   {
      call Shot_Prepare(48, 49) 
      call Ch_M16_Fire
      exit
   }

   if (ch.type = ctype_Liam)
   {
      call Shot_Prepare(50, 51) 
      call Ch_M16_Fire
      exit
   }

   if (ch.type = ctype_Dogstone)
   {
      call Shot_Prepare(96, 97) 
      call Ch_Pistol_Fire
      exit
   }
}



procedure Character_Shot(float ch_shot_param)
{
//ax = ch_shot_param
//str "CH_Shot %d"
//_call AddMessage
//_call PrintLogE

   get_objectdata "character"
   ch_damage_mask = ch.damagemask
   if (ch.type = ctype_Gorilla) { call Ch_Gorilla_Shot; exit }

   _call check_attack_aiming
   if (result < 0.5) 
   {
  //    str "check_attack_aiming shot"
//    _call AddMessage

     exit
   }

   if (ch.type = ctype_Bombear) { call Ch_Bombear_Shot; exit }
   if (ch.type = ctype_HRam)    { call Ch_HRam_Shot; exit }

   if (ch.type = ctype_HLeopard)
   { 
      call Shot_Prepare(LEOPARD_GUN, LEOPARD_GUN_FIRE)
      call Ch_M60_Shot
      exit
   }

   if (ch.type = ctype_BWolf)
   {
      call Shot_Prepare(11, 12)
      call Ch_Gauss_Shot
      exit
   }

   if (ch.type = ctype_WWolf) 
   {
      call Shot_Prepare(11, 12)
      call Ch_Gauss_Shot
      exit
   }

   if (ch.type = ctype_Helex) 
   {
      if (ch_shot_param = 0)
      {
         call Shot_Prepare(HELIX_GUN2, HELIX_GUN_FIRE2)
         call Ch_Helex_Shot
      }
     
      if (ch_shot_param = 1)
      {
         ax = ch_damage_mask & ChDamage4 
         if (ax=0)
         {
            call Shot_Prepare(HELIX_GUN1, HELIX_GUN_FIRE1)
            call Ch_Helex_Shot
         }
      }
      exit
   }

   if (ch.type = ctype_Tiger)
   { 
      call Fire_Prepare(12)
      call RandomizeVectorNV(128)
      dm_owner = index
      sound Sound_WeaponFire_TigerBazook
      call Emitted_MakeFire_Bazooka

      // call Fire_Prepare(22)
      // call Emitted_MakeFire_Bazooka
      exit
   }

   if (ch.type = ctype_Medic_M) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Shot
      exit
   }

   if (ch.type = ctype_Medic2_M) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Shot
      exit
   }

   if (ch.type = ctype_Medic3_M) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Shot
      exit
   }

   if (ch.type = ctype_IGuard) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Shot
      exit
   }

   if (ch.type = ctype_IGuard_Sniper) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_Sniper_Shot
      exit
   }

   if (ch.type = ctype_ITracker) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16Silent_Shot
      exit
   }

   if (ch.type = ctype_Soldier_1)
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Shot
      exit
   }

   if (ch.type = ctype_Soldier_2)
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Shot
      exit
   }

   if (ch.type = ctype_Soldier_3) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Shot
      exit
   }

   if (ch.type = ctype_Lion_leader)
   {
      call Shot_Prepare(62, 63)
      call Ch_M60_Shot
      exit
   }

   if (ch.type = ctype_Bull)
   {
      if (ch_shot_param = 0)
      {
         call Shot_Prepare(BULL_GUN1, BULL_GUN_FIRE1)
         call Ch_BullMinigun_Shot
      }

      if (ch_shot_param = 1)
      {
         call Shot_Prepare(BULL_GUN2, BULL_GUN_FIRE2)
         call Ch_BullCannon_Shot
      }
      exit
   }

   if (ch.type = ctype_MBeast)
   {
      call Fire_Prepare(MBEAST_GUN1)
      call Ch_MBeast_Plasma_Shot
      exit
   }

   if (ch.type = ctype_MBeast_Metal)
   {
      call Fire_Prepare(MBEAST_GUN1)
      call Ch_MBeast_Plasma_Shot
      exit
   }

   if (ch.type = ctype_MBeast_Back)
   {
      call Fire_Prepare(MBEAST_BACK_GUN)
      call Ch_MBeast_Plasma_Shot
      exit
   }

   if (ch.type = ctype_Malica) 
   {
      call Shot_Prepare(62, 63) 
      call Ch_M16_Shot
      exit
   }

   if (ch.type = ctype_Kurt) 
   {
      call Shot_Prepare(48, 49) 
      call Ch_M16_Shot
      exit
   }

   if (ch.type = ctype_Liam)
   {
      call Shot_Prepare(50, 51) 
      call Ch_M16_Shot
      exit
   }

   if (ch.type = ctype_Dogstone)
   {
      call Shot_Prepare(96, 97) 
      call Ch_Pistol_Shot
      exit
   }
}



procedure Character_Shot_Direct(float ch_shot_param)
{
//str "CH_Shot_Direct"
//_call AddMessage

   get_objectdata "character"
   ch_damage_mask = ch.damagemask

   if (ch.type = ctype_HHyena) 
   {
      dm_owner = index
      call Shot_Prepare(11, 12)
      call Emitted_MakeFire_Tesla
      exit
   }

   if (ch.type = ctype_HRam) 
   {
      call Shot_Prepare(11, 12)
      call Ch_ShotGun_Shot_Direct
      exit
   }

   if (ch.type = ctype_HLeopard)
   { 
      call Shot_Prepare(LEOPARD_GUN, LEOPARD_GUN_FIRE)
      call Ch_M60_Shot_Direct
      exit
   }

   if (ch.type = ctype_BWolf)
   { 
      call Shot_Prepare(11, 12)
      call Ch_Gauss_Shot_Direct
      exit
   }

   if (ch.type = ctype_WWolf)
   { 
      call Shot_Prepare(11, 12)
      call Ch_Gauss_Shot_Direct
      exit
   }

   if (ch.type = ctype_Tiger)
   { 
      call Shot_Prepare(11, 12)
      dm_owner = index
      call Emitted_MakeFire_Bazooka
      exit
   }

   if (ch.type = ctype_Helex) 
   {
      if (ch_shot_param = 0)
      {
         call Shot_Prepare(HELIX_GUN2, HELIX_GUN_FIRE2)
         call Ch_Helex_Shot_Direct
      }

      if (ch_shot_param = 1)
      {
         ax = ch_damage_mask & ChDamage4 
         if (ax=0)
         {
            call Shot_Prepare(HELIX_GUN1, HELIX_GUN_FIRE1)
            call Ch_Helex_Shot_Direct
         }
      }
      exit
   }

   if (ch.type = ctype_Medic_M) 
   {
      call Shot_Prepare(12, 13)
      call Ch_M16_Shot_Direct
      exit
   }

   if (ch.type = ctype_Medic2_M) 
   {
      call Shot_Prepare(12, 13)
      call Ch_M16_Shot_Direct
      exit
   }

   if (ch.type = ctype_Medic3_M) 
   {
      call Shot_Prepare(12, 13)
      call Ch_M16_Shot_Direct
      exit
   }

   if (ch.type = ctype_IGuard) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Shot_Direct
      exit
   }

   if (ch.type = ctype_IGuard_Sniper) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_Sniper_Shot_Direct
      exit
   }

   if (ch.type = ctype_ITracker) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16Silent_Shot_Direct
      exit
   }

   if (ch.type = ctype_Soldier_1) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Shot_Direct
      exit
   }

   if (ch.type = ctype_Soldier_2) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Shot_Direct
      exit
   }

   if (ch.type = ctype_Soldier_3) 
   {
      call Shot_Prepare(12, 13) 
      call Ch_M16_Shot_Direct
      exit
   }

   if (ch.type = ctype_Lion_leader)
   {
      call Shot_Prepare(62, 63)
      call Ch_M60_Shot_Direct
      exit
   }

   if (ch.type = ctype_Bull)
   {
      if (ch_shot_param = 0)
      {
         call Shot_Prepare(BULL_GUN1, BULL_GUN_FIRE1)
         call SwapVectors
         call Ch_Minigun_Shot_Direct
      }

      if (ch_shot_param = 1)
      {
         call Shot_Prepare(BULL_GUN2, BULL_GUN_FIRE2)
         call Ch_BullCannon_Shot_Direct
      }
      exit
   }

   if (ch.type = ctype_MBeast)
   {
      if (ch_shot_param = 0)
      {
         call Shot_Prepare(BULL_GUN1, BULL_GUN_FIRE1)
//         call SwapVectors
//         call Shot_Prepare(BULL_GUN_FIRE1, BULL_GUN1)
         call Ch_Minigun_Shot_Direct
      }

      if (ch_shot_param = 1)
      {
         call Shot_Prepare(BULL_GUN2, BULL_GUN_FIRE2)
         call Ch_BullCannon_Shot_Direct
      }
      exit
   }

   if (ch.type = ctype_Malica) 
   {
      call Shot_Prepare(62, 63) 
      call Ch_M16_Shot_Direct
      exit
   }

   if (ch.type = ctype_Kurt)
   {
      call Shot_Prepare(48, 49) 
      call Ch_M16_Shot_Direct
      exit
   }

   if (ch.type = ctype_Liam)
   {
      call Shot_Prepare(50, 51) 
      call Ch_M16_Shot_Direct
      exit
   }

   if (ch.type = ctype_Dogstone)
   {
      call Shot_Prepare(96, 97) 
      call Ch_Pistol_Shot_Direct
      exit
   }
}