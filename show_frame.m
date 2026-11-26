function show_frame(frame)
    global app_mode zoom_rect cmap
    
    imagesc(frame);
    cmap=colormap([0 0 0; colormap(hot(numel(unique(frame(:)))-1))]);
    axis off;
    
    if strcmp(app_mode,'explore')
        zoom_rect=imrect(gca, [0,0,0,0]);        
        explore_mouse_move()
        set(gcf,'WindowButtonMotionFcn',@(obj,event) explore_mouse_move());
        set(gcf,'WindowButtonDownFcn',@(obj,event) explore_click());        
 
    elseif strcmp(app_mode,'movie') 
        set(gcf,'WindowButtonMotionFcn','');
    end