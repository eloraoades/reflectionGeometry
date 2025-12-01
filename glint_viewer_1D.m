function glint_viewer_1D(x, y, eta, nx, ny, nz, ...
    kr_x, kr_y, kr_z, ...
    sun_dir, sensor_dir, ...
    glint_weight, sigma0_deg)
%GLINT_VIEWER_1D  Interactive sunglint viewer for a 1D wave (extruded along y).
%
%   Only the x-index matters. We fix the y-index to the center row.

[Ny, Nx] = size(eta);
domain_scale = max([range(x), range(y)]);
sigma0_rad = deg2rad(sigma0_deg);

% Row index fixed (middle of domain)
ic = round(Ny/2);

% Column index initial (middle of domain)
jc = round(Nx/2);

% ---------------------- Create figure & surface -----------------------
f = figure('Name','Glint Viewer (1D wave)','NumberTitle','off',...
    'Units','normalized','Position',[0.1 0.1 0.75 0.8]);

ax = axes('Parent',f,'Position',[0.08 0.15 0.7 0.8]);
surf(ax, x, y, eta, glint_weight);
shading interp; axis equal tight;
clim([0 1])
xlabel('x [m]'); ylabel('y [m]'); zlabel('\eta [m]');
rotate3d on; colormap(parula); colorbar;
% Recover az/el for sun
sun_az  = atan2d(sun_dir(2), sun_dir(1));
if sun_az < 0, sun_az = sun_az + 360; end

sun_el  = asind(sun_dir(3));

% Recover az/el for sensor
sen_az  = atan2d(sensor_dir(2), sensor_dir(1));
if sen_az < 0, sen_az = sen_az + 360; end

sen_el  = asind(sensor_dir(3));

% Set title
title(ax, {
    sprintf('Sun:    az %.1f°, el %.1f°', sun_az, sun_el), ...
    sprintf('Sensor: az %.1f°, el %.1f°', sen_az, sen_el)
    });

% Subsampled normals
step = 8;
[Xq, Yq] = meshgrid(x(1:step:end), y(1:step:end));
nxq = nx(1:step:end,1:step:end);
nyq = ny(1:step:end,1:step:end);
nzq = nz(1:step:end,1:step:end);
etaq= eta(1:step:end,1:step:end);
hold(ax,'on')
quiver3(ax,Xq,Yq,etaq,nxq,nyq,nzq,1,'k');

% Cosmetics
ax.XGrid='on'; ax.YGrid='on';
ax.ZGrid='off'; ax.ZColor='none';

% ---------------------- Draw vectors at (ic,jc) -----------------------
[P0, P_sun, P_ref, P_norm, P_sens, cone_surf, ...
    hSun, hRef, hNorm, hSens, hPoint] = ...
    make_vectors_and_cone_1D(ax, ...
    ic, jc, ...
    x, y, eta, nx, ny, nz, ...
    kr_x, kr_y, kr_z, ...
    sun_dir, sensor_dir, ...
    domain_scale, sigma0_rad);

% ---------------------- Angle text ------------------------------------
info_text = uicontrol('Style','text','Units','normalized',...
    'Position',[0.8 0.8 0.18 0.15], ...
    'HorizontalAlignment','left',...
    'BackgroundColor',get(f,'Color'),'FontSize',10);

update_angle_text();

% ---------------------- X-slider --------------------------------------
sX = uicontrol('Style','slider','Units','normalized',...
    'Position',[0.2 0.05 0.6 0.05],...
    'Min',1,'Max',Nx,'Value',jc,...
    'SliderStep',[1/(Nx-1),10/(Nx-1)],...
    'Callback',@slider_callback);

uicontrol('Style','text','Units','normalized',...
    'Position',[0.2 0.1 0.6 0.03],...
    'String','Column index (x)',...
    'BackgroundColor',get(f,'Color'));

% ---------------------- Slider callback -------------------------------
    function slider_callback(~,~)
        jc = max(1,min(Nx,round(get(sX,'Value'))));

        [P0_new,P_sun_new,P_ref_new,P_norm_new,P_sens_new,cone_surf_new] = ...
            update_vectors_and_cone_1D(ax, ...
            ic, jc, ...
            x, y, eta, nx, ny, nz, ...
            kr_x, kr_y, kr_z, ...
            sun_dir, sensor_dir, ...
            domain_scale, sigma0_rad, ...
            hSun,hRef,hNorm,hSens,hPoint,cone_surf);

        P0 = P0_new; P_sun = P_sun_new; P_ref = P_ref_new;
        P_norm = P_norm_new; P_sens = P_sens_new; cone_surf = cone_surf_new;

        update_angle_text();
    end

% ---------------------- Angle text update -----------------------------
    function update_angle_text()
        n0 = [nx(ic,jc), ny(ic,jc), nz(ic,jc)];
        dot_ns = dot(n0, sun_dir);
        dot_ns = max(min(dot_ns,1),-1);
        theta_i_deg = acosd(dot_ns);

        kr0 = [kr_x(ic,jc), kr_y(ic,jc), kr_z(ic,jc)];
        dot_vk = dot(kr0, sensor_dir);
        dot_vk = max(min(dot_vk,1),-1);
        theta_glint_deg = acosd(dot_vk);

        set(info_text,'String',sprintf( ...
            'ic = %d (fixed)\n jc = %d\n Incidence = %.2f°\n Glint = %.2f°\n x = %.2f m', ...
            ic,jc,theta_i_deg,theta_glint_deg,x(jc)));
    end

end
