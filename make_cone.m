function cone_surf = make_cone(ax, P0, kr0, domain_scale, sigma0_rad)
    h_cone = 0.6 * domain_scale;
    alpha  = sigma0_rad;

    ref = [0, 0, 1];
    if abs(dot(ref, kr0)) > 0.9
        ref = [1, 0, 0];
    end

    u = cross(kr0, ref); u = u / norm(u);
    v = cross(kr0, u);   v = v / norm(v);

    n_s   = 20;
    n_phi = 40;
    s_vec   = linspace(0, 1, n_s);
    phi_vec = linspace(0, 2*pi, n_phi);
    [Sg, PHI] = meshgrid(s_vec, phi_vec);

    H = Sg * h_cone;
    R = H * tan(alpha);
    X_local = R .* cos(PHI);
    Y_local = R .* sin(PHI);

    Xc = P0(1) + H*kr0(1) + X_local*u(1) + Y_local*v(1);
    Yc = P0(2) + H*kr0(2) + X_local*u(2) + Y_local*v(2);
    Zc = P0(3) + H*kr0(3) + X_local*u(3) + Y_local*v(3);

    cone_surf = surf(ax, Xc, Yc, Zc);
    set(cone_surf, 'FaceAlpha', 0.2, ...
                   'EdgeColor', 'none', ...
                   'FaceColor', 'cyan');
end