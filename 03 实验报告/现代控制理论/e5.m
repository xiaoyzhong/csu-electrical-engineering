%% 实验五：闭环系统极点配置与状态观测器设计
clc; clear; close all;

%% --- 系统定义 ---
A = [0 1 0; 0 0 1; -4 -3 -2];
B = [1; 3; -6];
C = [1 0 0];

n = length(A); 

% 1. 能控性判断
Mc = ctrb(A, B);
if rank(Mc) == n
    disp('系统完全能控');
else
    error('系统不可控');
end

% 2. 能观性判断
Mo = obsv(A, C);
if rank(Mo) == n
    disp('系统完全能观');
else
    warning('系统不可观');
end

Desire_Poles = [-1, -2, -3]; % 期望极点

disp('>>> 题 5.1：状态反馈极点配置 <<<');

%% 方法 1：直接计算法 
%令 |sI - (A-BK)| = (s+1)(s+2)(s+3)，对比系数求解 K
fprintf('\n--- (1) 直接计算法 ---\n');

syms s k1 k2 k3 real
K_sym = [k1 k2 k3];

% 1. 计算闭环特征多项式 
Char_Poly_Closed = collect(det(s*eye(3) - (A - B*K_sym)), s);

% 2. 计算期望特征多项式
% (s+1)(s+2)(s+3) = s^3 + 6s^2 + 11s + 6
Target_Poly = collect((s+1)*(s+2)*(s+3), s); 

% 3. 提取系数并求解线性方程组
coeffs_closed = coeffs(Char_Poly_Closed, s);
coeffs_target = coeffs(Target_Poly, s);

% 匹配系数
Eqns = coeffs_closed(1:3) == coeffs_target(1:3); % 忽略最高次项系数1
S = solve(Eqns, [k1 k2 k3]);

K1 = double([S.k1, S.k2, S.k3]);
disp('K (直接计算法) = '); disp(K1);


%% 方法 2：Ackermann 公式法
% K = [0 ... 1] * inv(Mc) * phi(A)
fprintf('\n--- (2) Ackermann 公式法 ---\n');

% 1. 计算能控性矩阵 Mc 能控性判断
Mc = [B, A*B, A^2*B];

if rank(Mc) == 3
    % 2. 计算期望特征多项式系数: s^3 + a2*s^2 + a1*s + a0
    P_poly = poly(Desire_Poles); 
    a2 = P_poly(2); a1 = P_poly(3); a0 = P_poly(4);
    
    % 3. 计算矩阵多项式 phi(A) = A^3 + a2*A^2 + a1*A + a0*I
    Phi_A = A^3 + a2*A^2 + a1*A + a0*eye(3);
    
    % 4. 应用 Ackermann 公式
    K2 = [0 0 1] * inv(Mc) * Phi_A;
    disp('K (Ackermann公式) = '); disp(K2);
else
    disp('系统不可控，无法配置极点');
end


%% 方法 3：调用 place 函数
% 原理：使用鲁棒的数值算法（如 Kautsky-Nichols-Van Dooren 算法）
fprintf('\n--- (3) 调用 place 函数 ---\n');

K3 = place(A, B, Desire_Poles);
disp('K (place函数) = '); disp(K3);

% 验证结果：计算配置后的闭环极点
Closed_Loop_Poles = eig(A - B*K3);
disp('验证闭环极点 (应为 -1, -2, -3):');
disp(Closed_Loop_Poles.');


%% --- 题 5.2：全维状态观测器设计 ---
disp(' ');
disp('>>> 题 5.2：全维状态观测器设计 <<<');

% 利用对偶性。
% 观测器极点配置问题 (A - LC) 等价于 控制器极点配置问题 (A' - C'L')
% 即：L = place(A', C', Poles)'

L = place(A', C', Desire_Poles)';

disp('观测器增益矩阵 L = ');
disp(L);

% 验证观测器极点
Observer_Poles = eig(A - L*C);
disp('验证观测器极点 (应为 -1, -2, -3):');
disp(Observer_Poles.');