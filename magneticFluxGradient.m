function Gz = magneticFluxGradient(z, params)
%MAGNETICFLUXGRADIENT 计算磁通量对位置的梯度 dPhi/dz
%   基于磁偶极子模型，计算N匝圆形线圈的磁通量梯度
%
%   输入:
%       z      - 磁铁位置（相对于线圈中心），单位：m
%       params - 包含系统参数的结构体
%           .mu0            - 真空磁导率 (T·m/A)
%           .magnet_moment  - 磁铁磁矩 (A·m²)
%           .coil_radius    - 线圈半径 (m)
%           .coil_turns     - 线圈匝数
%
%   输出:
%       Gz     - 磁通量梯度 dPhi/dz，单位：Wb/m = V·s/m
%
%   物理模型:
%   磁偶极子在轴线上的磁场：
%       Bz(z) = (mu0 * m) / (2*pi) * 1/(z^2 + Rc^2)^(3/2)
%   
%   通过单匝线圈的磁通量：
%       Phi_single(z) = (mu0 * m * Rc^2) / (2 * (Rc^2 + z^2)^(3/2))
%   
%   N匝线圈总磁通量：
%       Phi(z) = N * Phi_single(z)
%   
%   磁通量梯度（关键参数）:
%       G(z) = dPhi/dz = - (3 * mu0 * m * N * Rc^2 * z) / (2 * (Rc^2 + z^2)^(5/2))

    % 提取参数
    mu0 = params.mu0;
    m = params.magnet_moment;
    Rc = params.coil_radius;
    N = params.coil_turns;
    
    % 确保输入是列向量
    z = z(:);
    
    % 计算磁通量梯度
    % G(z) = dPhi/dz = - (3/2) * mu0 * m * N * Rc^2 * z / (Rc^2 + z^2)^(5/2)
    Gz = - (3 * mu0 * m * N * Rc^2 / 2) * z ./ ((Rc^2 + z.^2).^(5/2));
    
    % 处理特殊情况：z = 0 时，Gz = 0（对称性）
    % 这已经由公式自动处理
    
    % 单位检查：
    % [mu0] = T·m/A = N/A²
    % [m] = A·m²
    % [N] = 1
    % [Rc] = m
    % [z] = m
    % [Gz] = (N/A²) * (A·m²) * m² * m / m^5 = N·m²/A = Wb/m = V·s/m
    % 正确！
end
