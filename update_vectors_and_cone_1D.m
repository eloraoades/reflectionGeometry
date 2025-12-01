function [P0,P_sun,P_ref,P_norm,P_sens,cone_surf] = ...
    update_vectors_and_cone_1D(ax,ic,jc, ...
        x,y,eta,nx,ny,nz,kr_x,kr_y,kr_z, ...
        sun_dir,sensor_dir,domain_scale,sigma0_rad, ...
        hSun,hRef,hNorm,hSens,hPoint,cone_surf)

    x0 = x(jc);
    y0 = y(ic);
    z0 = eta(ic,jc);
    P0 = [x0,y0,z0];

    L_sun  = 0.4*domain_scale;
    L_ref  = 0.6*domain_scale;
    L_norm = 0.5*domain_scale;
    L_sens = 0.5*domain_scale;

    % Sun
    P_sun = P0 + L_sun*sun_dir;
    set(hSun,'XData',[P0(1) P_sun(1)], 'YData',[P0(2) P_sun(2)], 'ZData',[P0(3) P_sun(3)]);

    % Point
    set(hPoint,'XData',P0(1), 'YData',P0(2), 'ZData',P0(3));

    % Specular
    kr0 = [kr_x(ic,jc),kr_y(ic,jc),kr_z(ic,jc)];
    P_ref = P0 + L_ref*kr0;
    set(hRef,'XData',[P0(1) P_ref(1)], 'YData',[P0(2) P_ref(2)], 'ZData',[P0(3) P_ref(3)]);

    % Normal
    n0 = [nx(ic,jc),ny(ic,jc),nz(ic,jc)];
    P_norm = P0 + L_norm*n0;
    set(hNorm,'XData',[P0(1) P_norm(1)], 'YData',[P0(2) P_norm(2)], 'ZData',[P0(3) P_norm(3)]);

    % Sensor
    P_sens = P0 + L_sens*sensor_dir;
    set(hSens,'XData',[P0(1) P_sens(1)], 'YData',[P0(2) P_sens(2)], 'ZData',[P0(3) P_sens(3)]);

    % Cone
    if isvalid(cone_surf); delete(cone_surf); end
    cone_surf = make_cone(ax,P0,kr0,domain_scale,sigma0_rad);
end
