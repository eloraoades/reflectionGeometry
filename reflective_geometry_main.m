%% Part 0: Config 
close all; clear; 
q = genpath(cd); addpath(q);

%% Part 1: Define Variables 
% --- Free-surface grid & wave
Nx = 128; Ny = 32;
dx = 1; dy = 0.25;
mx = 4;               % Wavelengths in domain (x)
Hs = 3;             % Wave height [m] (not significant wave height yet) 

% --- Geometry: sun & sensor
% Angles in deg: azimuth from +x CCW, elevation above horizontal
az_sun_deg = 180;
el_sun_deg = 85;

az_sen_deg = 0;
el_sen_deg = 85;

%% Part 2: Calculations 

% 1) Free surface
%[x, y, eta] = freeSurface(Nx, Ny, dx, dy, mx, Hs);
[x, y, eta, meta] = freeSurfaceFFT1D(Nx, Ny, dx, dy, mx, Hs);
% 2) Normals via FFT
[nx, ny, nz, deta_dx, deta_dy] = surfaceNormalsFFT(x, y, eta);

% 3) Sun & sensor unit vectors
sun_dir    = dir_from_az_el(az_sun_deg,  el_sun_deg);
sensor_dir = dir_from_az_el(az_sen_deg,  el_sen_deg);

sx = sun_dir(1); sy = sun_dir(2); sz = sun_dir(3);

% 4) Specular reflection feild + incidence angle
[kr_x, kr_y, kr_z, theta_i, theta_i_deg] = ...
    specular_field(nx, ny, nz, sun_dir);

% --- Glint lobe width **ISOTROPIC** 
sigma0_deg = sigma0_from_slopes(deta_dx, deta_dy);

% --- Glint lobe width **ANISOTROPIC** 
[sigmaX_deg, sigmaY_deg] = sigmaXY_from_slopes(deta_dx,deta_dy); 


sigma0_deg = 5; 
%fprintf('Estimated sigma_0 from slopes: %.2f deg\n', sigma0_deg);

% 5) Glint weight over entire surface
glint_weight = glint_weight_from_specular( ...
                    kr_x, kr_y, kr_z, sensor_dir, sigma0_deg);

%% Part 3: Visualisations 

% ---------------------------------------------------------
% Part 4: Make side-profile GIF of moving vectors
% ---------------------------------------------------------

[X, Y] = meshgrid(x, y);

gif_name = 'glint_profile.gif';

make_glint_profile_gif( ...
    X, Y, eta, ...
    nx, ny, nz, ...
    kr_x, kr_y, kr_z, ...
    sun_dir, sensor_dir, ...
    glint_weight, sigma0_deg, ...
    gif_name);

 
%% Figure 1: Interactive viewer with sliders for (x,y) point

glint_viewer_1D( ...
    x, y, eta, nx, ny, nz, ...
    kr_x, kr_y, kr_z, ...
    sun_dir, sensor_dir, ...
   glint_weight, sigma0_deg ...
    );

%% Figure 2: Free surface 

figure;
surf(x, y, eta);
shading interp;
colormap(parula);
colorbar;

axis equal tight;
xlabel('x [m]'); ylabel('y [m]'); zlabel('\eta [m]');
title('Dummy 2D Free Surface');
rotate3d on;
box on;

%% Figure 3: Glint weight map 

figure;
imagesc(x, y, glint_weight);
set(gca, 'YDir', 'normal');
clim([0 1])
axis equal tight;
xlabel('x [m]'); ylabel('y [m]');
title(sprintf('Glint weight map (\\sigma_0 = %.1f^\\circ)', sigma0_deg));
colormap(hot); colorbar;
