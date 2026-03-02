function [damping_ratio, zeta_mech, zeta_em, omega0, Q, tau, c_em, c_total] = computeDampingParameters(params, z_eq)
%COMPUTEDAMPINGPARAMETERS 计算系统的阻尼参数和特征量
%   基于线性化分析，计算小振动时的阻尼参数
%
%   理论推导:
%   ==========
%   对于磁弹簧阻尼系统，电磁阻尼力为:
%       F_em = I * G(z)
%   其中感应电流 I = -G(z)*v / R (准静态近似)
%   因此:
%       F_em = -G(z)^2/R * v = -c_em * v
%
%   电磁阻尼系数:
%       c_em = G(z)^2 / R
%
%   注意: c_em 是位置z的函数，因为G(z)依赖于z。
%   对于小振动，使用参考位置(如初始振幅)处的G值:
%       c_em_eff = G(z_ref)^2 / R
%
%   总阻尼系数:
%       c_total = c_mech + c_em_eff = c + G(z_ref)^2/R
%
%   阻尼比:
%       zeta = c_total / (2*sqrt(m*k)) = zeta_mech + zeta_em
%
%   衰减时间常数(欠阻尼情况):
%       tau = 1 / (zeta * omega0) = 2*m / c_total
%
%   输入:
%       params - 系统参数结构体
%       z_eq   - 参考位置(用于计算等效G值)，默认使用初始振幅的1/10
%
%   输出:
%       damping_ratio - 总阻尼比 zeta = zeta_mech + zeta_em
%       zeta_mech     - 机械阻尼比
%       zeta_em       - 电磁阻尼比
%       omega0        - 固有角频率 (rad/s)
%       Q             - 品质因数
%       tau           - 衰减时间常数 (s)
%       c_em          - 电磁阻尼系数 (N·s/m)
%       c_total       - 总阻尼系数 (N·s/m)

    % 提取参数
    m = params.mass;
    c = params.damping_coeff;
    k = params.spring_constant;
    R = params.resistance;
    L = params.inductance;
    
    %% 1. 固有频率 (无阻尼)
    omega0 = sqrt(k / m);
    
    %% 2. 机械阻尼参数
    % 机械阻尼系数: c (直接给定)
    c_mech = c;
    
    % 机械阻尼比
    zeta_mech = c_mech / (2 * sqrt(m * k));
    
    %% 3. 电磁阻尼参数
    % 对于电磁阻尼，阻尼系数 c_em = G(z)^2 / R
    % 由于G(z)是位置的函数，需要选择一个参考位置
    
    if nargin < 2 || isempty(z_eq)
        % 默认使用特征位置: 假设初始振幅为5cm，使用1/10作为参考
        z_ref = 0.005;  % 5mm
    else
        z_ref = abs(z_eq) / 10;  % 使用初始振幅的1/10
        if z_ref < 0.001  % 最小1mm
            z_ref = 0.001;
        end
    end
    
    % 计算参考位置的磁通量梯度
    Gz_ref = magneticFluxGradient(z_ref, params);
    
    % 电磁阻尼系数 (等效)
    % c_em = G(z)^2 / R
    c_em = (Gz_ref)^2 / R;
    
    % 电磁阻尼比
    zeta_em = c_em / (2 * sqrt(m * k));
    
    %% 4. 总阻尼参数
    % 总阻尼系数
    c_total = c_mech + c_em;
    
    % 总阻尼比
    damping_ratio = zeta_mech + zeta_em;
    
    %% 5. 品质因数
    % Q = 1 / (2*zeta) = 总能量 / (每周期能量损失)
    if damping_ratio > 0
        Q = 1 / (2 * damping_ratio);
    else
        Q = Inf;  % 无阻尼
    end
    
    %% 6. 衰减时间常数
    % 对于欠阻尼振荡 (zeta < 1):
    %   x(t) = A * exp(-zeta*omega0*t) * cos(omega_d*t + phi)
    %   振幅包络: A(t) = A0 * exp(-t/tau)
    %   因此: tau = 1 / (zeta * omega0) = 2*m / c_total
    %
    % 对于过阻尼振荡 (zeta > 1):
    %   x(t) = A1*exp(-t/tau1) + A2*exp(-t/tau2)
    %   其中 tau1 = 1/((zeta - sqrt(zeta^2 - 1))*omega0)
    %         tau2 = 1/((zeta + sqrt(zeta^2 - 1))*omega0)
    %   主导衰减由较慢的tau1决定
    
    if damping_ratio < 1
        % 欠阻尼
        tau = 1 / (damping_ratio * omega0);
        % 等价于: tau = 2*m / c_total
        
        % 阻尼振荡频率
        omega_d = omega0 * sqrt(1 - damping_ratio^2);
        f_d = omega_d / (2*pi);
        
    elseif damping_ratio == 1
        % 临界阻尼
        tau = 1 / omega0;  % = 2*m / c_total
        omega_d = 0;
        f_d = 0;
        
    else
        % 过阻尼
        % 较慢的指数衰减主导
        tau = 1 / ((damping_ratio - sqrt(damping_ratio^2 - 1)) * omega0);
        % 这个值大于欠阻尼情况的tau
        omega_d = 0;
        f_d = 0;
    end
    
    %% 7. 显示结果
    fprintf('\n');
    fprintf('╔══════════════════════════════════════════════════════════╗\n');
    fprintf('║           阻尼参数分析 (电磁阻尼理论)                      ║\n');
    fprintf('╠══════════════════════════════════════════════════════════╣\n');
    fprintf('║ 参考位置: z_ref = %.4f mm                                 ║\n', z_ref*1000);
    fprintf('║ G(z_ref) = %.6e V·s/m                                   ║\n', Gz_ref);
    fprintf('╠══════════════════════════════════════════════════════════╣\n');
    fprintf('║ 阻尼系数:                                                 ║\n');
    fprintf('║   机械阻尼系数 c_mech = %.6f N·s/m                      ║\n', c_mech);
    fprintf('║   电磁阻尼系数 c_em = %.6f N·s/m                        ║\n', c_em);
    fprintf('║   总阻尼系数 c_total = %.6f N·s/m                       ║\n', c_total);
    fprintf('╠══════════════════════════════════════════════════════════╣\n');
    fprintf('║ 阻尼比:                                                   ║\n');
    fprintf('║   机械阻尼比 ζ_mech = %.4f                               ║\n', zeta_mech);
    fprintf('║   电磁阻尼比 ζ_em = %.4f                                 ║\n', zeta_em);
    fprintf('║   总阻尼比 ζ = %.4f                                      ║\n', damping_ratio);
    fprintf('╠══════════════════════════════════════════════════════════╣\n');
    fprintf('║ 特征频率:                                                 ║\n');
    fprintf('║   固有角频率 ω₀ = %.4f rad/s                             ║\n', omega0);
    fprintf('║   固有频率 f₀ = %.4f Hz                                  ║\n', omega0/(2*pi));
    if damping_ratio < 1
        fprintf('║   阻尼振荡频率 ω_d = %.4f rad/s                        ║\n', omega_d);
        fprintf('║   阻尼振荡频率 f_d = %.4f Hz                           ║\n', f_d);
    end
    fprintf('╠══════════════════════════════════════════════════════════╣\n');
    fprintf('║ 品质因数 Q = %.4f                                        ║\n', Q);
    fprintf('║ 衰减时间常数 τ = %.4f s                                  ║\n', tau);
    fprintf('╠══════════════════════════════════════════════════════════╣\n');
    
    if damping_ratio < 0.1
        fprintf('║ 系统状态: 欠阻尼（振荡明显）                              ║\n');
    elseif damping_ratio < 1
        fprintf('║ 系统状态: 欠阻尼（振荡衰减）                              ║\n');
    elseif damping_ratio == 1
        fprintf('║ 系统状态: 临界阻尼（最快无振荡）                          ║\n');
    else
        fprintf('║ 系统状态: 过阻尼（缓慢无振荡）                            ║\n');
    end
    fprintf('╚══════════════════════════════════════════════════════════╝\n');
    
    %% 8. 附加信息: 不同阻尼机制的贡献
    if c_total > 0
        mech_contrib = c_mech / c_total * 100;
        em_contrib = c_em / c_total * 100;
        fprintf('\n阻尼机制贡献:\n');
        fprintf('  机械阻尼: %.1f%%\n', mech_contrib);
        fprintf('  电磁阻尼: %.1f%%\n', em_contrib);
    end
    
    %% 9. 极限情况分析
    fprintf('\n极限情况分析:\n');
    fprintf('  R → ∞ (开路): c_em → 0, ζ → ζ_mech = %.4f\n', zeta_mech);
    fprintf('  R → 0 (短路): c_em → ∞, ζ → ∞ (过阻尼)\n');
    
    % 计算临界电阻 (使 ζ = 1)
    if zeta_mech < 1
        c_critical = 2*sqrt(m*k) - c_mech;
        if c_critical > 0 && Gz_ref ~= 0
            R_critical = (Gz_ref)^2 / c_critical;
            fprintf('  临界电阻 (ζ = 1): R_crit ≈ %.2f Ω\n', R_critical);
        end
    end
end
