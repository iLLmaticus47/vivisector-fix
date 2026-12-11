
float tcamera.x
float tcamera.y
float tcamera.z
float tcamera.a
float tcamera.b
float tcamera.g
float tcamera.w
float tcamera.h

float camera_xwavefreq
float camera_xwaveamp
float camera_zwavefreq
float camera_zwaveamp
float camera_ywavefreq
float camera_ywaveamp


float player_heady = 200

float stereo_mode
float stereo_alpha = 0.002
float stereo_step  = 2

float zoom_fov = 90
float zoom_time 

procedure calc_camera_zoom
{
  if (zoom_time <= 0) exit
  if (zoom_time <= delta_t) zoom_time = delta_t

  if (zoom_fov < render_fov)
      render_fov -= delta_t*(render_fov - zoom_fov)/zoom_time

  if (zoom_fov > render_fov)
      render_fov += delta_t*(zoom_fov  - render_fov)/zoom_time

   zoom_time -= delta_t
}


procedure game_setup_camera(float flymode)
{
   //if (debug_fly!=0) {
   // _call MessageBeep
   // exit
   //}

   get_objectdata "Camera"

   tcamera.x = camera.x
   tcamera.y = camera.y
   tcamera.z = camera.z

   tcamera.a = camera.alpha;
   tcamera.b = camera.beta;
   tcamera.g = camera.gamma;

   tcamera.w = camera.w
   tcamera.h = camera.h
  
   if (debug_fly) {
    goto SET2
   }

//======= get player data ========//
   get_objectdata "cplayer"

   if (extcameramode)
   {
      ax = video.cy*4/3
      if (video.cx < ax) ax = video.cx
      tcamera.w = 1/tan(extcamera.fov*_an2rad2)*ax
      tcamera.h = tcamera.w*render_fovyscale
      current_camera_w = tcamera.w 
      tcamera.x = extcamera.x
      tcamera.y = extcamera.y
      tcamera.z = extcamera.z
      tcamera.a = extcamera.alpha
      tcamera.b = extcamera.beta  + sin(time/4)/100
      tcamera.g = extcamera.gamma + cos(time/4)/100
      goto SET
   }

   weapon_opticmode = 0
   float optic_weapon = 0
   if (pl.weapon = wtype_sniper)      optic_weapon = 1
   if (pl.weapon = wtype_armorsniper) optic_weapon = 1
   if (pl.weapon = wtype_gauss)       optic_weapon = 1
   if (optic_weapon)
   if (zoom_power > 1)
      weapon_opticmode = 1

   if (pl.health = 0)
   {
//     call apply_camera_ext_ani
//     external_view = 1
   }

    tcamera.x = pl.pos.x
    tcamera.y = pl.pos.y
    tcamera.z = pl.pos.z
    tcamera.y +=pl.heady
//    tcamera.y += player_heady

    tcamera.a = pl.alpha
    tcamera.b = pl.beta
    tcamera.g = 0

//================================//

   call set_camera_format

   if (flymode) goto SET2

   if (model_view)
   {
      call apply_camera_ani
      _call getmodelviewpos
      tcamera.x = vector.x + pl.pos.x
      tcamera.y = vector.y + pl.pos.y
      tcamera.z = vector.z + pl.pos.z
      goto SET;
   }

   if (external_view)
   {
      call apply_camera_ext_ani
      goto SET;
   }

   if (pl.health = 0)
   {
      call apply_camera_dead
      goto SET
   }

   call apply_camera_ani
   
   if (player_uw)
     call apply_underwater

//====== set camera data =========//
:SET

   if (stereo_mode)
   {
      ax = takt & 1;
      bx = 1;
      if (ax) bx = -1;
      _fsina = sin(tcamera.a);
      _fcosa = cos(tcamera.a);
      tcamera.x += _fcosa*bx*stereo_step
      tcamera.z += _fsina*bx*stereo_step
      tcamera.a -= bx * stereo_alpha
   }

   call dizzy
   call quake_camera

   if (camera_xwaveamp>0.0001)
   {
      dx = sin(time*_pi*camera_xwavefreq) * camera_xwaveamp
      _fcosa = cos(tcamera.a)
      _fsina = sin(tcamera.a)
      tcamera.g += dx * _fcosa
      tcamera.b += dx * _fsina
   }

   if (camera_zwaveamp!=0)
   {
      dx = sin(time*_pi*camera_zwavefreq) * camera_zwaveamp
      _fcosa = sin(tcamera.a)
      _fsina = cos(tcamera.a)
      tcamera.g -= dx * _fcosa
      tcamera.b += dx * _fsina
   }

   if (camera_ywaveamp>0.001)
   {
      dx = sin(time*_pi*camera_ywavefreq) * camera_ywaveamp
      tcamera.y += dx
   }
        
:SET2
   camera.x = tcamera.x
   camera.y = tcamera.y
   camera.z = tcamera.z

   camera.alpha = tcamera.a
   camera.beta  = tcamera.b
   camera.gamma = tcamera.g

   camera.w = tcamera.w
   camera.h = tcamera.h

   set_objectdata "Camera"
}


float splash_time
float optic_zoompower = 2

procedure set_camera_format
{
   if (player_uw=0)
     splash_time = 0

   float optic_weapon
   optic_weapon = 0
   if (pl.weapon = wtype_sniper)      optic_weapon = 1;
   if (pl.weapon = wtype_armorsniper) optic_weapon = 1;
   if (pl.weapon = wtype_gauss)       optic_weapon = 1;
   cx = delta_t*8
   if (optic_weapon = 0)
   {
      ax = zoom_power
      ax -= cx

      if (pl.keyflags & kfZoom) 
      {
         ax += cx
         ax += cx
      }
      if (pl.weapon = wtype_pistol)    { minmax 1, 2;   goto SET_ZOOM_POWER; }
      if (pl.weapon = wtype_ppsh)      { minmax 1, 1.5; goto SET_ZOOM_POWER; }
      if (pl.weapon = wtype_m16)       { minmax 1, 2.5; goto SET_ZOOM_POWER; }
      if (pl.weapon = wtype_m16silent) { minmax 1, 2;   goto SET_ZOOM_POWER; }
      if (pl.weapon = wtype_m60)       { minmax 1, 2;   goto SET_ZOOM_POWER; }

      minmax 1,1.5
   }

   if (optic_weapon = 1)
   {
      ax = zoom_power
   //   ax -= cx
      if (weapon_opticmode = 1)
      {
         if (pl.keyflags & kfZoomIn) 
         {
            ax += cx
            ax += cx
            minmax 1.1,6
         }
         if (pl.keyflags & kfZoomOut) 
         {
            ax -= cx
            ax -= cx
            minmax 1.1,6
         }
         optic_zoompower = ax;        
      }
      if (ZoomPressed=0) 
      if (pl.keyflags & kfZoom) 
      {
         ZoomPressed=1
         // weapon_opticmode = 1 - weapon_opticmode
         if (weapon_opticmode = 1) ax = 1
         if (weapon_opticmode = 0)
         {
             ax = optic_zoompower
             if (ax<2) ax = 2;
         }
      }
      bx = pl.keyflags & kfZoom
      if (bx = 0) 
      {
         ZoomPressed = 0
      }

   }

SET_ZOOM_POWER:
   minmax 1,6
   zoom_power = ax

//strf "Zoom Power %f"
//_call AddMessage

   stack0 = 1/tan(render_fov*_an2rad2)
   if (player_uw)
      call add_uw_deform

   ax = video.cy*4/3
   if (video.cx < ax) ax = video.cx
   stack0 *= ax*zoom_power;
   //*(1+weapon_opticmode*2)

   stack1 = stack0*render_fovyscale
   tcamera.w = stack0
   tcamera.h = stack1
   current_camera_w = tcamera.w
}


procedure RestoreCameraZoom()
{
   stack0 = 1/tan(render_fov*_an2rad2);
   if (player_uw)
      call add_uw_deform
   stack0 *= video.cx*3;
   stack1 = stack0*render_fovyscale
   tcamera.w = stack0
   tcamera.h = stack1
   current_camera_w = tcamera.w

   get_objectdata "Camera"

   camera.w = tcamera.w
   camera.h = tcamera.h

   set_objectdata "Camera"
  _call tnl_setupprojection
}

procedure RestoreCameraZoom4Mask()
{
   //stack0 = 1/tan(render_fov*_an2rad2);
   stack0 = 1
   if (player_uw)
      call add_uw_deform
   stack0 *= video.cx;
   stack1 = stack0*render_fovyscale
   tcamera.w = stack0
   tcamera.h = stack1
   current_camera_w = tcamera.w

   get_objectdata "Camera"

   camera.w = tcamera.w
   camera.h = tcamera.h

   set_objectdata "Camera"
  _call tnl_setupprojection
}

procedure apply_camera_dead
{
   float cbeta = 0.3
   float calpha = time; 
     calpha = pl.alpha
     cbeta  = pl.beta  

   _nv.x = 0
   _nv.z = 0
   _nv.y = -200
   _call MoveObject(&tcamera.x, &_nv.x, 96);   

   tcamera.a = calpha
   tcamera.b = 0.3
//cbeta
   tcamera.g = 0.3

//   tcamera.x = pl.pos.x
//   tcamera.y = pl.pos.y
//   tcamera.z = pl.pos.z
//   tcamera.y +=pl.heady

   ax = pl.alpha
}


procedure apply_camera_ext_ani
{
//========== planar_speed =============//
   float cbeta = 0.3
   float calpha = time; 
   //calpha /=2;
//   if (pl.health > 0)
//    {
     calpha = pl.alpha
     cbeta  = pl.beta  
//    }

   _fcosa  = cos(calpha)
   _fsina  = sin(calpha)
   _fcosb  = cos(cbeta)
   _fsinb  = sin(cbeta)

   _nv.x = -_fsina*400*_fcosb
   _nv.z =  _fcosa*400*_fcosb
   _nv.y = 400*_fsinb
   _call MoveObject(&tcamera.x, &_nv.x, 96);   

   tcamera.a = calpha
   tcamera.b = cbeta
   tcamera.g = 0

//   tcamera.x = pl.pos.x
//   tcamera.y = pl.pos.y
//   tcamera.z = pl.pos.z
//   tcamera.y +=pl.heady

   ax = pl.alpha
}

procedure apply_camera_ani
{
//========== planar_speed =============//
   ax  = sqrt( sqr(pl.speed.x) + sqr(pl.speed.z) )
   minmax 0,8

//======= gamma ===========//
   bx = sin(time * 7.7) * 0.0012
   tcamera.g = ax
   tcamera.g *= bx


//===== steps dy = planarspeed * sin(time/65)*2.2 =========//
   bx = ax * sin(time*15.4)*2.2
   tcamera.y +=bx
}


procedure add_uw_deform
{
   splash_time += delta_t * _pi
   if (splash_time>_pi2)
     splash_time = _pi2

   cx = -sin(splash_time)
   stack0 += (cx+1)/1.5
   stack1 -= (cx+1)/16      

   bx = time*5.5
   stack0 += (cos(bx)+1)/30
   stack1 += (sin(bx)+1)/30
}

procedure apply_underwater
{
   tcamera.y -= 64
   ax = time*2.77
   tcamera.a += cos(ax) / 120
   tcamera.b += sin(ax) / 100
   tcamera.y -= sin(ax) * 4
}

procedure dizzy
{
   if (godmode > 0) 
   {
      camera_xwavefreq = 0
      camera_xwaveamp  = 0
      camera_zwavefreq = 0
      camera_zwaveamp  = 0

      dizzy_time = -1
      exit
   }
   if (dizzy_time >= 0)
   {
      camera_xwavefreq = 0.5
      camera_xwaveamp  = 0.5*dizzy_time
//      camera_zwavefreq = 0.5
//      camera_zwaveamp  = dizzy_amp_x
      dizzy_time -= delta_t * 1.1
      exit
   }
   if (dizzy_time < -5) exit
   if (dizzy_time < 0)
   { 
      camera_xwavefreq = 0
      camera_xwaveamp  = 0
      camera_zwavefreq = 0
      camera_zwaveamp  = 0
   }
   dizzy_time = -10
}


procedure quake_camera
{
//   if (godmode > 0) 
//   {
//      quake_time = -1
//      exit
//   }

   if (quake_time >= 0)
   {
      camera_ywavefreq = 0.5
      camera_ywaveamp  = 50*quake_time
      quake_time -= delta_t * 1.1
      exit
   }
   if (quake_time < -5) exit
   if (quake_time < 0)
   {
      camera_ywavefreq = 0
      camera_ywaveamp  = 0
   }
   quake_time = -10
}

procedure MakeRadialQuake(float q_radius, float q_power)
{
   if (external_view) exit;
 
   get_objectdata "splayer"
   vector.x -= pl.pos.x
   vector.y -= pl.pos.y
   vector.z -= pl.pos.z

   _call VectorLength(&vector.x)

   if (result > q_radius) exit;

   camera_ywavefreq = 0
   camera_ywaveamp  = 0

   quake_time = q_power*(q_radius-result)/q_radius;
}
