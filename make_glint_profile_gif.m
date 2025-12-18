function make_glint_profile_gif( ...
        x, y, eta, nx, ny, nz, ...
        kr_x, kr_y, kr_z, ...
        sun_dir, sensor_dir, ...
        glint_weight, sigma0_deg, ...
        gif_filename)

%MAKE_GLINT_PROFILE_GIF  Side-view GIF of 1D wave with moving glint vectors.

% ---------------------- Basic grid info ------------------------------
[Ny, Nx] = size(eta);
ic = round(Ny/2);           % center row (same as in glint_viewer_1D)

x_row   = x(ic, :);
eta_row = eta(ic, :);
nx_row  = nx(ic, :);
ny_row  = ny(ic, :);
nz_row  = nz(ic, :);

krx_row = kr_x(ic, :);
kry_row = kr_y(ic, :);
krz_row = kr_z(ic, :);

gw_row  = glint_weight(ic, :);

% ---------------------- Vector geometry in x–z plane ----------------
sun_xz = [sun_dir(1),  sun_dir(3)];
sun_xz = sun_xz ./ norm(sun_xz);

sens_xz = [sensor_dir(1), sensor_dir(3)];
sens_xz = sens_xz ./ norm(sens_xz);

% Characteristic scales for plotting
Lx = range(x_row);
Lz = range(eta_row);
if Lz == 0
    Lz = 1;
end
Lvec = 1.5 * Lz;

% Indices along x over which to animate
jc_list = 1:2:Nx;

% ---------------------- Create figure -------------------------------
fig = figure('Name','Glint profile animation', ...
             'NumberTitle','off', ...
             'Color','w', ...
             'Units','normalized', ...
             'Position',[0.1 0.1 0.8 0.6]);

ax = axes('Parent',fig);
hold(ax,'on');

% Surface profile
plot(ax, x_row, eta_row, 'b-', 'LineWidth', 2);

% Static normals
step_norm = 8;
idx_norm = 1:step_norm:Nx;
nx_p = nx_row(idx_norm);
nz_p = nz_row(idx_norm);
len_n = sqrt(nx_p.^2 + nz_p.^2);
nx_p = nx_p ./ len_n;
nz_p = nz_p ./ len_n;

quiver(ax, x_row(idx_norm), eta_row(idx_norm), ...
       0.5*Lz * nx_p, 0.5*Lz * nz_p, ...
       0, 'k');

% Highlight point (x_jc, eta_jc)
jc0 = jc_list(1);
P0x = x_row(jc0);
P0z = eta_row(jc0);

hPoint = plot(ax, P0x, P0z, 's', ...
    'MarkerSize', 10, ...
    'MarkerEdgeColor','k', ...
    'MarkerFaceColor',[1 1 0]);

% Normal at current point in x–z plane
n0 = [nx_row(jc0), nz_row(jc0)];
n0 = n0 ./ norm(n0);
hNorm = plot(ax, ...
    [P0x, P0x + Lvec*n0(1)], ...
    [P0z, P0z + Lvec*n0(2)], ...
    'k-', 'LineWidth', 2);

% Sun vector
hSun = plot(ax, ...
    [P0x, P0x + Lvec*sun_xz(1)], ...
    [P0z, P0z + Lvec*sun_xz(2)], ...
    'r-', 'LineWidth', 2);

% Specular reflection vector
k0_xz = [krx_row(jc0), krz_row(jc0)];
k0_xz = k0_xz ./ norm(k0_xz);
hRef = plot(ax, ...
    [P0x, P0x + Lvec*k0_xz(1)], ...
    [P0z, P0z + Lvec*k0_xz(2)], ...
    'Color', [0.93,0.69,0.13], 'LineStyle', '-', 'LineWidth', 2);

% Sensor vector
hSens = plot(ax, ...
    [P0x, P0x + Lvec*sens_xz(1)], ...
    [P0z, P0z + Lvec*sens_xz(2)], ...
    'Color', [0.30,0.75,0.93], 'LineWidth', 2);

set(ax, 'FontSize', 18)
xlabel(ax,'x [m]');
ylabel(ax,'\eta [m]');
grid(ax,'on');
axis(ax,'equal');
xlim(ax, [0, 40]);
%xlim(ax, [min(x_row), max(x_row)]);
pad = 0.8*Lz;
ylim(ax, [min(eta_row)-pad, max(eta_row)+(2*pad)]);

drawnow;

% ---------------------- GIF initialisation ---------------------------
frame = getframe(fig);
[imind, cm] = rgb2ind(frame2im(frame), 256);
imwrite(imind, cm, gif_filename, 'gif', ...
        'Loopcount', inf, 'DelayTime', 0.05);

% ---------------------- Animation loop -------------------------------
for n = 2:numel(jc_list)

    jc = jc_list(n);
    P0x = x_row(jc);
    P0z = eta_row(jc);

    % --- highlighted moving point (color by glint weight) ---
    gw = gw_row(jc);
    gw = max(0, min(1, gw));      % clamp
    pt_color = [1, 1, 0] * gw + [0, 0, 1] * (1-gw);

    set(hPoint, 'XData', P0x, 'YData', P0z, ...
        'MarkerFaceColor', pt_color);

    % --- normal at P0 in x–z plane ---
    n0 = [nx_row(jc), nz_row(jc)];
    n0 = n0 ./ norm(n0);
    set(hNorm, ...
        'XData', [P0x, P0x + Lvec*n0(1)], ...
        'YData', [P0z, P0z + Lvec*n0(2)]);

    % --- sun vector (origin moves only) ---
    set(hSun, ...
        'XData', [P0x, P0x + Lvec*sun_xz(1)], ...
        'YData', [P0z, P0z + Lvec*sun_xz(2)]);

    % --- specular reflection vector ---
    k0_xz = [krx_row(jc), krz_row(jc)];
    k0_xz = k0_xz ./ norm(k0_xz);
    set(hRef, ...
        'XData', [P0x, P0x + Lvec*k0_xz(1)], ...
        'YData', [P0z, P0z + Lvec*k0_xz(2)]);

    % --- sensor vector (origin moves only) ---
    set(hSens, ...
        'XData', [P0x, P0x + Lvec*sens_xz(1)], ...
        'YData', [P0z, P0z + Lvec*sens_xz(2)]);

    % --- 3D angles (physics) ---
    n3  = [nx_row(jc), ny_row(jc), nz_row(jc)];
    n3  = n3 ./ norm(n3);
    kr3 = [krx_row(jc), kry_row(jc), krz_row(jc)];
    kr3 = kr3 ./ norm(kr3);

    cos_i  = dot(n3, sun_dir);
    cos_i  = max(min(cos_i,1),-1);
    theta_i_deg = acosd(cos_i);

    cos_g  = dot(kr3, sensor_dir);
    cos_g  = max(min(cos_g,1),-1);
    theta_g_deg = acosd(cos_g);

    % --------- NEW: leave a white box if within glint cone ----------
    if theta_g_deg <= sigma0_deg                        % <<< added
        plot(ax, P0x, P0z, 's', ...                     % <<< added
             'MarkerSize', 8, ...                       % <<< added
             'MarkerEdgeColor','k', ...                 % <<< added
             'MarkerFaceColor','w');                    % <<< added
    end                                                 % <<< added
    % ---------------------------------------------------------------

    legend([hNorm hSens hSun hRef], ...
           {'n: normal', 'v: view (sensor)', 's: sun','r: reflection'}, ...
           'FontSize',14, 'Location','bestoutside');

    drawnow;

    % --- write frame to GIF ---
    frame = getframe(fig);
    [imind, cm] = rgb2ind(frame2im(frame), 256);
    imwrite(imind, cm, gif_filename, 'gif', ...
            'WriteMode', 'append', 'DelayTime', 0.25);
end

fprintf('GIF saved to %s\n', gif_filename);
end
