function [P0,P_sun,P_ref,P_norm,P_sens,cone_surf, ...
          hSun,hRef,hNorm,hSens,hPoint] = ...
    make_vectors_and_cone_1D(ax,ic,jc, ...
            x,y,eta,nx,ny,nz,kr_x,kr_y,kr_z, ...
            sun_dir,sensor_dir,domain_scale,sigma0_rad)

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
    hSun = plot3(ax,[P0(1) P_sun(1)], [P0(2) P_sun(2)], [P0(3) P_sun(3)], ...
                 'r-','LineWidth',2);

    % Point marker
    hPoint = scatter3(ax,P0(1),P0(2),P0(3),80,'r','filled');

    % Specular
    kr0 = [kr_x(ic,jc),kr_y(ic,jc),kr_z(ic,jc)];
    P_ref = P0 + L_ref*kr0;
    hRef = plot3(ax,[P0(1) P_ref(1)], [P0(2) P_ref(2)], [P0(3) P_ref(3)], ...
                 'c-','LineWidth',2);

    % Normal
    n0 = [nx(ic,jc),ny(ic,jc),nz(ic,jc)];
    P_norm = P0 + L_norm*n0;
    hNorm = plot3(ax,[P0(1) P_norm(1)], [P0(2) P_norm(2)], [P0(3) P_norm(3)], ...
                  'k-','LineWidth',3);

    % Sensor
    P_sens = P0 + L_sens*sensor_dir;
    hSens = plot3(ax,[P0(1) P_sens(1)], [P0(2) P_sens(2)], [P0(3) P_sens(3)], ...
                  'm-','LineWidth',2);

    % Cone
    cone_surf = make_cone(ax,P0,kr0,domain_scale,sigma0_rad);
end
