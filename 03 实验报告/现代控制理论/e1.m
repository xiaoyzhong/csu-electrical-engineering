%% 初始化
clc; clear; close all;

%% 题 1.1: 传递函数转状态空间

disp(' 1.1 结果');

% 1. 输入传递函数系数
num = [1, 5, 8];             % 分子系数
den = [1, 2, 6, 3, 9];       % 分母系数

% 2. 转换为状态空间模型 (获得A, B, C, D矩阵)
[A, B, C, D] = tf2ss(num, den);

% 显示结果
disp('状态矩阵 A ='); disp(A);
disp('输入矩阵 B ='); disp(B);
disp('输出矩阵 C ='); disp(C);
disp('直接传递矩阵 D ='); disp(D);

sys_tf = tf(num, den);
sys_ss = ss(sys_tf);


%% 题 1.2: 状态空间转传递函数
% 题目: 已知 A, B, C, D (D默认为0)

disp('-------- 题 1.2 结果 --------');

% 1. 输入状态空间矩阵
A2 = [0, 1, 0; 
      0, 0, 1; 
     -4, -3, -2];
B2 = [1; 3; -6];
C2 = [1, 0, 0];
D2 = 0;

% 2. 求系统的传递函数
[num2, den2] = ss2tf(A2, B2, C2, D2);

% 3. 生成并显示传递函数对象
sys_result = tf(num2, den2);

disp('计算得到的传递函数为：');
sys_result