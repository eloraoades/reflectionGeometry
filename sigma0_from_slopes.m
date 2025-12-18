function [sigma0_deg] = sigma0_from_slopes(deta_dx, deta_dy, factor)
%SIGMA0_FROM_SLOPES  Estimate **isotropic** glint half-width sigma_0 [deg] 
%   from surface slopes.

%   deta_dx, deta_dy : slope fields ∂η/∂x, ∂η/∂y
%   factor           : optional scaling factor (default = 1)
%                      sigma0 ≈ factor * atan(rms_slope)
%
%   Returns:
%       sigma0_deg   : angular half-width [deg]

    if nargin < 3
        factor = 1.0;
    end

    % Mean square slope (MSS) = <p^2 + q^2>
    mss = mean(deta_dx.^2 + deta_dy.^2, 'all');

    % RMS slope
    slope_rms = sqrt(mss);

    % Small-slope approx: tilt angle ~ atan(slope_rms)
    sigma0_rad = factor * atan(slope_rms);

    % convert to degrees
    sigma0_deg = rad2deg(sigma0_rad); 

end
