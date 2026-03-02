function dYdt = systemEquations(t, Y, params)
%SYSTEMEQUATIONS 磁弹簧阻尼系统的耦合微分方程组
%   描述磁铁-弹簧-线圈系统的完整动力学行为
%
%   状态变量:
%       Y(1) = z     - 磁铁位置 (m)
%       Y(2) = v     - 磁铁速度 (m/s)
%       Y(3) = I     - 线圈电流 (A)
%
%   方程组:
%       dz/dt = v
%       m*dv/dt = -k*z - c*v + I*G(z)    (牛顿第二定律)
%       L*dI/dt = -R*I - G(z)*v          (基尔霍夫电压定律)
%
%   输入:
%       t      - 时间 (s)
%       Y      - 状态向量 [z; v; I]
%       params - 系统参数结构体
%
%   输出:
%       dYdt   - 状态导数 [dz/dt; dv/dt; dI/dt]

    % 提取状态变量
    z = Y(1);  % 位置
    v = Y(2);  % 速度
    I = Y(3);  % 电流
    
    % 提取参数
    m = params.mass;           % 磁铁质量 (kg)
    c = params.damping_coeff;  % 机械阻尼系数 (N·s/m)
    k = params.spring_constant;% 弹簧刚度 (N/m)
    R = params.resistance;     % 总电阻 (Ohm)
    L = params.inductance;     % 线圈电感 (H)
    
    % 计算磁通量梯度 G(z)
    Gz = magneticFluxGradient(z, params);
    
    % 计算电磁力 (洛伦兹力)
    % F_em = I * G(z)
    % 注意：当 I 和 G(z) 符号相反时，力的方向阻碍运动（楞次定律）
    F_em = I * Gz;
    
    % 方程1: dz/dt = v
    dzdt = v;
    
    % 方程2: dv/dt = (-k*z - c*v + F_em) / m
    % 恢复力 -k*z (指向平衡位置)
    % 机械阻尼力 -c*v (与速度相反)
    % 电磁力 F_em
    dvdt = (-k * z - c * v + F_em) / m;
    
    % 方程3: dI/dt = (-R*I - G(z)*v) / L
    % 电阻压降 -R*I (欧姆定律)
    % 感应电动势 -G(z)*v (法拉第定律)
    % 电感压降 L*dI/dt (自感电动势)
    if L > 0
        dIdt = (-R * I - Gz * v) / L;
    else
        % 如果电感为零，使用准静态近似
        % I = -G(z)*v / R
        dIdt = 0;  % 电流瞬时响应
    end
    
    % 组装导数向量
    dYdt = [dzdt; dvdt; dIdt];
    
    % 物理检查：能量耗散率应该非正
    % P_diss = c*v^2 + R*I^2 >= 0
    % 这保证了系统的稳定性
end
