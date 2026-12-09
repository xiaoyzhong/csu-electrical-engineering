clc; clear; close all
%% 2.1: SISO 系统状态方程求解 

disp('-------- 题 2.1 计算结果 --------');

% 1. 定义系统矩阵
A = [0, 1; -2, -3];
B = [3; 0];
C = [1, 1];
D = 0;

% 创建状态空间模型
sys = ss(A, B, C, D);

% (1) u=0, x(0)=[1; -1]', 求 t=0.5 时的矩阵系数及状态响应
t_spec = 0.5;
x0_1 = [1; -1];
Phi = expm(A * t_spec);      % 状态转移矩阵
x_resp_1 = Phi * x0_1;       % 状态响应
disp(['t = ', num2str(t_spec), ' 时的状态转移矩阵 Phi:']); disp(Phi);
disp(['t = ', num2str(t_spec), ' 时的状态响应 x(t):']); disp(x_resp_1);



% (2) u=1(t), x(0)=[0; 0]'
figure(1);
[y2, t2, x2] = step(sys); % 获取输出y, 时间t, 状态x

% 绘图：分为上下两栏
subplot(2, 1, 1);
plot(t2, y2, 'b-', 'LineWidth', 1.5);
title('题2.1(2) 阶跃 - 输出响应 y(t)');
xlabel('t (s)'); ylabel('Amplitude'); grid on;

subplot(2, 1, 2);
plot(t2, x2, 'LineWidth', 1.5); % 这里会画出 x1 和 x2 两条线
legend('x_1', 'x_2');
title('题2.1(2) 阶跃 - 状态响应 x(t)');
xlabel('t (s)'); ylabel('State Value'); grid on;



% (3) u = 1 + e^(-t)cos(3t), x(0)=[0; 0]'
t = 0:0.01:10;
u3 = 1 + exp(-t) .* cos(3*t);

figure(2);
[y3, t3, x3] = lsim(sys, u3, t);

subplot(2, 1, 1);
plot(t3, y3, 'b-', 'LineWidth', 1.5);
title('题2.1(3) 输出响应 y(t)');
xlabel('t (s)'); ylabel('Amplitude'); grid on;

subplot(2, 1, 2);
plot(t3, x3, 'LineWidth', 1.5);
legend('x_1', 'x_2');
title('题2.1(3) 状态响应 x(t)');
xlabel('t (s)'); ylabel('State Value'); grid on;



% (4) u=0, x(0)=[1; 2]'
x0_4 = [1; 2];

figure(3);
[y4, t4, x4] = initial(sys, x0_4);

subplot(2, 1, 1);
plot(t4, y4, 'b-', 'LineWidth', 1.5);
title('题2.1(4) 零输入 - 输出响应 y(t)');
xlabel('t (s)'); ylabel('Amplitude'); grid on;

subplot(2, 1, 2);
plot(t4, x4, 'LineWidth', 1.5);
legend('x_1', 'x_2');
title('题2.1(4) 零输入 - 状态响应 x(t)');
xlabel('t (s)'); ylabel('State Value'); grid on;



% (5) 余弦输入 u=cos(t) 和初始状态 x(0)=[1; 1]'
u5 = cos(t);
x0_5 = [1; 1];

figure(4);
[y5, t5, x5] = lsim(sys, u5, t, x0_5);

subplot(2, 1, 1);
plot(t5, y5, 'b-', 'LineWidth', 1.5);
title('题2.1(5) 全响应 - 输出响应 y(t)');
xlabel('t (s)'); ylabel('Amplitude'); grid on;

subplot(2, 1, 2);
plot(t5, x5, 'LineWidth', 1.5);
legend('x_1', 'x_2');
title('题2.1(5) 全响应 - 状态响应 x(t)');
xlabel('t (s)'); ylabel('State Value'); grid on;


%% 题 2.2: 连续系统的离散化
disp(' ');
disp('-------- 题 2.2 计算结果 --------');

% 定义连续系统矩阵 
A2 = [0, 1; -25, -4];
B2 = [0; 1];
% 假设输出矩阵为单位阵以便观察所有状态
C2 = eye(2); 
D2 = [0; 0];

sys_cont = ss(A2, B2, C2, D2);

%采样周期 T = 0.05s
T = 0.05;
sys_disc1 = c2d(sys_cont, T, 'zoh'); % 零阶保持器离散化

disp(['采样周期 T = ', num2str(T), ' 时的离散系统矩阵 (G, H):']);
disp('G (Ad) = '); disp(sys_disc1.A);
disp('H (Bd) = '); disp(sys_disc1.B);

