function explore_click()
    global depth_map center width zoom_rect_frac resolution depth_levels log_colour computation_mode
    pixel_coords=get(gca,'CurrentPoint');
    pixel_coords=pixel_coords(1,[1 2]);
    if strcmp(computation_mode,'gpu')
        top_left=round(pixel_coords-zoom_rect_frac*resolution/2);
        bottom_right=round(pixel_coords+zoom_rect_frac*resolution/2);
        D_sub=depth_map(top_left(2):bottom_right(2),top_left(1):bottom_right(1));
        if log_colour
            min_depth=min(exp(D_sub(:))-1)
        else
            min_depth=min(D_sub(:))
        end
    end
    center=pixel_to_complex(pixel_coords);    
    if strcmp(get(gcf,'SelectionType'),'normal')
        width=zoom_rect_frac*width;
    elseif strcmp(get(gcf,'SelectionType'),'alt')
        width=width/zoom_rect_frac;
    end
    depth_map=generate_frame(width,center,resolution,depth_levels,log_colour,computation_mode,min_depth);
    %D=D*depth_levels/max(D(:))+1;
    show_frame(depth_map);
end