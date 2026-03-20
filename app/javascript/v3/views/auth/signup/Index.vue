<script setup>
import { computed } from 'vue';
import { useStore } from 'vuex';
import SignupForm from './components/Signup/Form.vue';

const store = useStore();
const globalConfig = computed(() => store.getters['globalConfig/get']);
const isAChatwootInstance = computed(
  () => globalConfig.value.installationName === 'Chatwoot'
);
</script>

<template>
  <div
    class="relative w-full min-h-screen flex items-center justify-center bg-white sm:bg-slate-50 p-4 sm:p-6"
  >
    <div
      class="w-full max-w-md rounded-2xl border border-slate-200 bg-white p-8 shadow-sm sm:p-10"
    >
      <a href="/" class="block w-fit">
        <img
          :src="globalConfig.logo"
          :alt="globalConfig.installationName"
          class="block w-auto h-7"
        />
      </a>
      <h2 class="mt-6 text-2xl font-semibold text-slate-900">
        {{
          isAChatwootInstance
            ? $t('REGISTER.GET_STARTED')
            : $t('REGISTER.TRY_WOOT')
        }}
      </h2>
      <p class="mt-2 text-sm text-slate-600">
        {{ $t('REGISTER.HAVE_AN_ACCOUNT') }}
        <router-link
          class="font-medium text-orange-500 hover:text-orange-600"
          to="/app/login"
        >
          {{ $t('REGISTER.LOGIN_LINK') }}
        </router-link>
      </p>
      <SignupForm />
      <p class="mt-6 text-center">
        <a href="/" class="text-sm text-slate-500 hover:text-orange-500">
          {{ $t('LOGIN.BACK_TO_HOME') }}
        </a>
      </p>
    </div>
  </div>
</template>
