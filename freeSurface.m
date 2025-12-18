function [x, y, eta] = freeSurface(Nx, Ny, dx, dy, mx, Hs)
% freeSurface2D  Generate a simple 2D free surface η(x,y)
%                periodic in x and repeated in y.
%
% Inputs
%   Nx   : number of grid points in x
%   Ny   : number of grid points in y
%   dx   : grid spacing in x [m]
%   dy   : grid spacing in y [m]
%   mx   : mode number (integer, number of wavelengths in domain along x)
%   Hs   : wave height [m] (used as single-wave height => amplitude = Hs/2)
%
% Outputs
%   x    : 1 x Nx array of x positions [m]
%   y    : 1 x Ny array of y positions [m]
%   eta  : Ny x Nx array of free surface elevations [m]

    % Spatial grids
    Lx = (Nx-1) * dx;
    %Ly = (Ny-1) * dy;

    x  = (0:Nx-1) * dx;
    y  = (0:Ny-1) * dy;

    if rem(Lx, mx)
        fprintf('Please select a wavenumber that is divisible by: %.2f', Lx);
    end 

    % Wavenumber in x (Nyquist-friendly periodicity)
    kx = 2*pi*mx / Lx;    % [rad/m]

    % 2D grids: rows = y, cols = x (MATLAB surf convention)

    % Amplitude: H = 2a
    A = Hs / 2;

    [X, ~] = meshgrid(x, y);
    
    % Surface: varies in x, constant along y => crests parallel to y
    eta = A * sin(kx .* X);
end
