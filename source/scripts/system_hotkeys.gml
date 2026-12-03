//most engine hotkeys are handled here

//restart
if (key_restart(vi_pressed) && !global.no_restart) {
    if (is_ingame() && !global.pause) {
        if (room==global.difficulty_room) {
            Player.dead=1
            room_restart()
            exit
        }
        with (FadeWarp) if (fadestate!=0) instance_destroy()
        if(global.death_music_id) global.formerPosition = sound_get_pos(global.death_music_id)
        global.wasDead = Player.dead
        savedata_load()
    }
}
//Wowozela
if(!global.pause){
    if( mouse_check_button(mb_left) ){
        if(instance_number(WowoOrb)==0){
            i=instance_create(mouse_room_x(),mouse_y,WowoOrb)
            i.direction=point_direction(0,0,mouse_x,mouse_y)
            i.doPlayer=false
        }
    }
    if(mouse_wheel_up() and !cutscene){if(camera_get_zoom()<32) camera_zoom(camera_get_zoom()+0.1*dt) show_message_right("zoom: "+string(camera_get_zoom()))
    }else if(mouse_wheel_down() and !cutscene) {if(camera_get_zoom()>1) camera_zoom(max(1,camera_get_zoom()-0.1*dt)) show_message_right("zoom: "+string(camera_get_zoom()))
    }else if(mouse_check_button(mb_middle) and !cutscene) camera_zoom(1)
}

//pause
if (is_ingame() && !global.no_pause) {
    if (pause_delay<=0) {
        if (key_pause(vi_pressed)) {
            if (!global.pause) {

                instance_create(0,0,PauseMenu)
            } else {

                instance_destroy_id(PauseMenu)
            }
        }
    } else {
        pause_delay-=1
    }
    //unfocus pause doesn't care about pause delay
    if (global.unfocus_pause) {
        if (!global.pause && !window_has_focus() && !unfocus_paused) {
            instance_create(0,0,PauseMenu)
            unfocus_paused=1
        } else if (global.pause && window_has_focus() && unfocus_paused) {
            instance_destroy_id(PauseMenu)
            unfocus_paused=0
        }
    }
}

if (!global.no_quit) {
    //escape key
    if (keyboard_check_pressed(vk_escape) || scheduled_close_button) {
        if (global.esc_always_quits || scheduled_close_button) {
            with (FadeWarp) if (fadestate!=0) instance_destroy()
            event_game_end()
        } else if (is_ingame()) {
            if (global.pause){
                instance_destroy_id(PauseMenu)
            } else {
                with (FadeWarp) if (fadestate!=0) instance_destroy()
                instance_activate_all_safe()
                if (global.gen_thumb) generate_save_thumbnail(1)
                savedata_write()
                room_goto(rmTitle)
            }
        } else {
            with (FadeWarp) if (fadestate!=0) instance_destroy()
            if (room=rmMenu) room_goto(rmTitle)
            else event_game_end()
        }
    }
    
    //close game
    if (keyboard_check_pressed(vk_f4) && keyboard_check(vk_alt)) {
        with (FadeWarp) if (fadestate!=0) instance_destroy()
        event_game_end()
    }
    
    //go to title
    if (keyboard_check_pressed(vk_f2)) {
        with (FadeWarp) if (fadestate!=0) instance_destroy()
        instance_activate_all_safe()
        if (is_ingame()) {
            instance_destroy_id(PauseMenu)
            savedata_write()
            room_goto(rmTitle)
        } else room_goto(rmTitle)
    }
}

//toggle mute
if (keyboard_check_pressed(ord("M"))) {
    if (settings("musvol")!=0) {
        settings("stored mus vol",settings("musvol"))
        settings("musvol",0)
        show_message_right("Muted music")
    } else {
        settings("musvol",settings("stored mus vol"))
        show_message_right("Unmuted music")
    } 
    sound_kind_volume(1,settings("musvol")) 
}

//toggle fullscreen
if ((keyboard_check(vk_alt) && keyboard_check_pressed(vk_return)) || keyboard_check_pressed(vk_f11) || (keyboard_check_pressed(vk_f4) && !keyboard_check(vk_alt))) {
    if (settings("fullscreen")) {
        settings("screenscale",1)
        settings("fullscreen",0)
    } else if (settings("screenscale")<global.dmaxscale) {
        settings("screenscale",settings("screenscale")+0.5) 
    } else {
        settings("fullscreen",1)
    }
    update_fullscreen()
    input_clear()
}

//take a screenshot
if (keyboard_check_pressed(vk_f9)) {
    take_screenshot()
}
