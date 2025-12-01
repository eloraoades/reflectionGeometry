function [nx, ny, nz, deta_dx, deta_dy] = surfaceNormalsFFT(x, y, eta)
% surfaceNormalsFFT  Compute free-surface normal unit vectors using FFTs.
%
%   Inputs
%   ------
%   x      : 1 x Nx array of x positions [m], uniform spacing
%   y      : 1 x Ny array of y positions [m], uniform spacing
%   eta    : Ny x Nx array of free surface elevations z = eta(x,y) [m]
%
%   Outputs
%   -------
%   nx, ny, nz : Ny x Nx arrays of normal unit vector components
%   deta_dx    : Ny x Nx array of ∂η/∂x
%   deta_dy    : Ny x Nx array of ∂η/∂y
%
%   Assumes periodic boundaries in x and y (FFT-friendly).

    % Grid sizes
    [Ny, Nx] = size(eta);

    % Grid spacings (assumed uniform)
    dx = x(2) - x(1);
    dy = y(2) - y(1);

    % Effective periodic domain lengths for FFT
    % For x = (0:Nx-1)*dx, this gives Lx = Nx*dx, consistent with fft2
    Lx = dx * Nx;
    Ly = dy * Ny;

    % 1D wavenumber vectors (radians per meter)
    %
    % Frequencies: 0, 1, 2, ..., floor(N/2)-1, -ceil(N/2), ..., -1
    kx_vec = (2*pi/Lx) * [0:floor(Nx/2)-1, -ceil(Nx/2):-1];
    ky_vec = (2*pi/Ly) * [0:floor(Ny/2)-1, -ceil(Ny/2):-1];

    % 2D wavenumber fields
    [KX, KY] = meshgrid(kx_vec, ky_vec);  % size Ny x Nx

    % Forward FFT of eta
    Eta_hat = fft2(eta);

    % Spectral derivatives
    deta_dx_hat = 1i .* KX .* Eta_hat;
    deta_dy_hat = 1i .* KY .* Eta_hat;

    % Back to physical space
    deta_dx = real(ifft2(deta_dx_hat));
    deta_dy = real(ifft2(deta_dy_hat));

    % Non-normalized normals
    nx_raw = -deta_dx;
    ny_raw = -deta_dy;
    nz_raw =  ones(size(eta));

    % Normalize
    normN = sqrt(nx_raw.^2 + ny_raw.^2 + nz_raw.^2);

    nx = nx_raw ./ normN;
    ny = ny_raw ./ normN;
    nz = nz_raw ./ normN;
end

