function [x, y, eta, meta] = freeSurfaceFFT1D(Nx, Ny, dx, dy, mx, Hs, relBandwidth, seed)
% freeSurfaceFFT1D  1D-in-x random sea surface via FFT spectral synthesis,
%                   repeated in y (crests mostly parallel to y).
%
% Inputs
%   Nx, Ny      : grid points
%   dx, dy      : spacing [m]
%   mx          : peak-mode number (sets peak wavenumber kp = 2*pi*mx/Lx)
%   Hs          : significant wave height [m] (target), Hs = 4*sqrt(var(eta))
%   relBandwidth: relative spectral width (e.g. 0.15 to 0.40). Default 0.25
%   seed        : RNG seed (integer). Default 0
%
% Outputs
%   x, y  : coordinate arrays
%   eta   : Ny x Nx surface elevations [m]
%   meta  : struct with useful spectral info

    if nargin < 7 || isempty(relBandwidth), relBandwidth = 0.25; end
    if nargin < 8 || isempty(seed), seed = 0; end

    % -------------------------
    % 1) Grid and wavenumbers
    % -------------------------
    Lx = Nx * dx;               % use Nx*dx for strict FFT periodicity
    x  = (0:Nx-1) * dx;
    y  = (0:Ny-1) * dy;

    % FFT wavenumber grid (rad/m), consistent with MATLAB fft ordering
    k = (2*pi/Lx) * [0:(Nx/2)  (-Nx/2+1):-1];   % works when Nx is even
    % If Nx is odd, you can adapt; for now assume Nx even (typical).

    dk = 2*pi / Lx;             % wavenumber bin width (rad/m)

    % Peak wavenumber set by "mode number" mx (your old control knob)
    kp = 2*pi*mx / Lx;          % [rad/m]

    % -------------------------
    % 2) Choose an elevation spectrum S_eta(k)
    % -------------------------
    % A simple, physically reasonable first choice:
    %   - a unimodal spectrum in k (Gaussian in k),
    %   - no DC component,
    %   - energy concentrated around kp, with tunable bandwidth.
    %
    % IMPORTANT: S_eta(k) is *variance density* of elevation:
    %   var(eta) = ∫_0^∞ S_eta(k) dk  (1D, one-sided)
    %
    sigma_k = relBandwidth * kp;                    % [rad/m]
    kpos = abs(k);

    S0 = exp(-0.5 * ((kpos - kp)/sigma_k).^2);
    S0(kpos == 0) = 0;                              % no mean offset
    S0(kpos > 4*kp) = 0;                            % optional high-k cutoff

    % Normalize S_eta so that m0 (variance) matches Hs via Hs = 4*sqrt(m0)
    m0_target = (Hs/4)^2;                           % target variance [m^2]

    % Build one-sided spectrum using only positive k bins (exclude k=0 and Nyquist)
    posIdx = 2:(Nx/2);                              % k = dk, 2dk, ..., (N/2-1)dk
    Spos_raw = S0(posIdx);

    % Set amplitude scale so sum(S_eta * dk) = m0_target
    scale = m0_target / (sum(Spos_raw) * dk);
    Spos = scale * Spos_raw;                        % one-sided S_eta(k) for k>0

    % -------------------------
    % 3) Random-phase complex coefficients with Hermitian symmetry
    % -------------------------
    rng(seed);

    % For a 1D real signal:
    %   eta_hat(k_n) = A_n * exp(i phi_n)
    % and variance contribution per positive k bin:
    %   var ≈ sum Spos(k_n) * dk
    % A consistent discrete choice is:
    %   A_n = sqrt(2 * Spos(k_n) * dk)
    % (the factor 2 accounts for ±k pairs)
    A = sqrt(2 * Spos * dk);
    phi = 2*pi*rand(size(A));

    eta_hat = complex(zeros(1, Nx));
    eta_hat(1) = 0;                                  % DC = 0

    % Positive k bins
    eta_hat(posIdx) = A .* exp(1i * phi);

    % Nyquist (for even Nx) must be purely real for a real signal; set to 0 here
    eta_hat(Nx/2 + 1) = 0;

    % Negative k bins via Hermitian symmetry
    negIdx = (Nx/2 + 2):Nx;
    eta_hat(negIdx) = conj(fliplr(eta_hat(2:Nx/2)));

    % -------------------------
    % 4) Inverse FFT to get eta(x), then repeat in y
    % -------------------------
    eta_1d = real(ifft(eta_hat, 'symmetric'));       % 1 x Nx
    eta = repmat(eta_1d, Ny, 1);                     % Ny x Nx

    % -------------------------
    % 5) Safety rescale (numerical drift) to hit Hs exactly
    % -------------------------
    m0 = var(eta_1d, 1);                             % population variance
    Hs_now = 4*sqrt(m0);
    if Hs_now > 0
        eta = eta * (Hs / Hs_now);
        eta_1d = eta_1d * (Hs / Hs_now);
        m0 = var(eta_1d, 1);
        Hs_now = 4*sqrt(m0);
    end

    % Meta for debugging/plots
    meta = struct();
    meta.Lx = Lx;
    meta.dk = dk;
    meta.k = k;
    meta.kp = kp;
    meta.sigma_k = sigma_k;
    meta.m0_target = m0_target;
    meta.m0 = m0;
    meta.Hs_now = Hs_now;
end
