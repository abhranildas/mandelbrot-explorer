function explore_mouse_move()
    global zoom_rect zoom_rect_size location show_x_center show_y_center
    zoom_rect_width=zoom_rect_size(1);
    zoom_rect_height=zoom_rect_size(2); 
    
    coords=get(gca,'CurrentPoint');
    
    left=coords(1,1)-zoom_rect_width/2;
    top=coords(1,2)-zoom_rect_height/2;

    setPosition(zoom_rect,[left,top,zoom_rect_width,zoom_rect_height]);    
    location=pixel_to_complex(coords);
    set(uicontrol(show_x_center),'String',real(location));
    set(uicontrol(show_y_center),'String',imag(location));
end